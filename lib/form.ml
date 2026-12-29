(** A form: controls that show view state and change it, and a button that asks
    for an operation defined elsewhere. The operation is never run: its endings
    must each be covered, and an expectation says which ending to try (V9). *)

open Model
open Words

(* ---- What a form says ---- *)

type holds =
  | A_record of string * string option
      (** of a type; and, for [a bicycle of the customer], that view state *)
  | An_ending of string  (** of what, in words *)
  | Given of string  (** a record the operation gives, of a type *)

type state = { state : string; holds : holds; at : int }

type says =
  | Always of term list
  | By_result of string * (string * term list * int) list

type choice = {
  offers : string;  (** a type *)
  of_state : string option;
  by : string option;  (** in order of a field *)
  each : term list;
}

type asks = {
  sentence : string;
  gives_to : string option;
  result : string option;
  ask_line : int;
}

type what =
  | Choice of string * choice
  | Button of { label : string; enabled : string option; asks : asks option }
  | Words of says

type control = { what : what; present : string option; line : int }

type t = {
  name : string;
  file : string;
  line : int;
  data : (string * int) option;
  states : state list;
  controls : control list;
  clears : (string * string list * int) list;
  with_set : (string * int) option;
  expect : Source.node list;
  tasks : (string * int) list;  (** [reader can:] *)
}

let is_form (n : Source.node) =
  drop "visualization " n.text <> None
  && List.exists
       (fun (c : Source.node) -> c.text = "a column, top to bottom:")
       n.children

let control_name c =
  match c.what with
  | Choice (s, _) -> "choice of " ^ s
  | Button _ -> "button"
  | Words _ -> "text"

(* ---- Reading ---- *)

(** [customer is chosen], [there is a result]: that a view state has a value. *)
let condition s =
  match (drop_end " is chosen" s, drop "there is " s) with
  | Some x, _ -> Some (without_article x)
  | _, Some x when without_article x <> x -> Some (without_article x)
  | _ -> None

let list_of s = split ", " s |> List.concat_map (fun x -> split " and " x)

let control sink (n : Source.node) : control option =
  let twice = ref [] in
  let once (c : Source.node) k =
    if List.mem k !twice then
      Reader.problem sink c.line "\"%s\" is given twice." k;
    twice := k :: !twice
  in
  let present = ref None and enabled = ref None in
  let unread c = Reader.unread sink c "here" in
  let when_ (c : Source.node) k cell s =
    once c k;
    Reader.leaf sink c;
    match condition s with
    | Some x -> cell := Some (x, c.line)
    | None ->
        Reader.unread sink c "as \"NAME is chosen\" or \"there is a NAME\""
  in
  let words (c : Source.node) s =
    let t = Reader.terms s in
    Reader.spaces sink c.line t;
    t
  in
  (* What every control may say of itself; the rest is given to [other]. *)
  let each other =
    List.iter
      (fun (c : Source.node) ->
        match drop "present when " c.text with
        | Some s -> when_ c "present when" present s
        | None -> other c)
      n.children
  in
  let result what =
    Option.map
      (fun what -> { what; present = Option.map fst !present; line = n.line })
      what
  in
  match (n.text, drop "a choice of " n.text) with
  | _, Some state ->
      let offers = ref None and says = ref None in
      each (fun c ->
          match (drop "offers " c.text, drop "each says " c.text) with
          | Some o, _ ->
              once c "offers";
              Reader.leaf sink c;
              let o, by =
                match cut ", in order of " o with
                | Some (o, f) -> (o, Some f)
                | None -> (o, None)
              in
              offers :=
                Some
                  (match cut " of the " o with
                  | Some (o, s) -> (o, Some s, by)
                  | None -> (o, None, by))
          | _, Some s ->
              once c "each says";
              Reader.leaf sink c;
              says := Some (words c s)
          | _ -> unread c);
      if !offers = None then
        Reader.problem sink n.line "Say what the choice of %s offers." state;
      if !says = None then
        Reader.problem sink n.line
          "Say what is said of each %s offered, as in \"each says name\"." state;
      result
        (match (!offers, !says) with
        | Some (offers, of_state, by), Some each ->
            Some (Choice (state, { offers; of_state; by; each }))
        | _ -> None)
  | "a button", _ ->
      let label = ref None and asks = ref None in
      each (fun c ->
          match (drop "says " c.text, drop "enabled when " c.text) with
          | Some s, _ -> (
              once c "says";
              Reader.leaf sink c;
              match quoted s with
              | Some q -> label := Some q
              | None -> Reader.unread sink c "as a button's words, in quotes")
          | _, Some s -> when_ c "enabled when" enabled s
          | _ when c.text = "when pressed:" -> (
              once c "when pressed";
              let ask = ref None and result = ref None in
              List.iter
                (fun (p : Source.node) ->
                  match
                    ( drop "ask for: " p.text,
                      drop_end " becomes how it ended" p.text )
                  with
                  | Some sentence, _ ->
                      if !ask <> None then
                        Reader.problem sink p.line
                          "A second operation asked for by a button cannot be \
                           read by this version.";
                      let gives =
                        List.filter_map
                          (fun (g : Source.node) ->
                            Reader.leaf sink g;
                            match drop "gives: the " g.text with
                            | Some s -> Some s
                            | None ->
                                Reader.unread sink g "as \"gives: the NAME\"";
                                None)
                          p.children
                      in
                      if List.length gives > 1 then
                        Reader.problem sink p.line
                          "What the operation gives is named twice.";
                      ask := Some (sentence, List.nth_opt gives 0, p.line)
                  | _, Some s ->
                      Reader.leaf sink p;
                      if !result <> None then
                        Reader.problem sink p.line
                          "\"becomes how it ended\" is given twice.";
                      result := Some (without_article s)
                  | _ -> Reader.unread sink p "as what a press does")
                c.children;
              match !ask with
              | None ->
                  Reader.problem sink c.line
                    "Say what is asked for, as in \"ask for: SENTENCE\"."
              | Some (sentence, gives_to, ask_line) ->
                  asks :=
                    Some { sentence; gives_to; result = !result; ask_line })
          | _ -> unread c);
      if !label = None then
        Reader.problem sink n.line "The button does not say anything.";
      if !asks = None && not (List.mem "when pressed" !twice) then
        Reader.problem sink n.line "Pressing the button does nothing.";
      result
        (Option.map
           (fun label ->
             Button { label; enabled = Option.map fst !enabled; asks = !asks })
           !label)
  | "a text", _ ->
      let says = ref None in
      each (fun c ->
          match
            ( drop "says " c.text,
              Option.bind (drop "says, by " c.text) (drop_end ":") )
          with
          | _, Some by ->
              once c "says";
              says :=
                Some
                  (By_result
                     ( without_article by,
                       List.filter_map
                         (fun (w : Source.node) ->
                           Reader.leaf sink w;
                           match key w.text with
                           | Some (e, s) when s <> "" ->
                               Some (e, words w s, w.line)
                           | _ ->
                               Reader.unread sink w "as \"ENDING: WORDS\"";
                               None)
                         c.children ))
          | Some s, _ ->
              once c "says";
              Reader.leaf sink c;
              says := Some (Always (words c s))
          | _ -> unread c);
      if !says = None then
        Reader.problem sink n.line "The text does not say anything.";
      result (Option.map (fun s -> Words s) !says)
  | _ ->
      Reader.unread sink n "as a control";
      None

let read sink file name (n : Source.node) : t =
  let data = ref None and states = ref [] and controls = ref [] in
  let clears = ref []
  and with_set = ref None
  and expect = ref []
  and tasks = ref [] in
  let seen = ref [] in
  List.iter
    (fun (c : Source.node) ->
      let k = Option.map fst (key c.text) in
      let k =
        if Option.bind k (drop "expect, with ") <> None then Some "expect"
        else k
      in
      Option.iter
        (fun k ->
          if List.mem k !seen then
            Reader.problem sink c.line "\"%s:\" is given twice." k;
          seen := k :: !seen)
        k;
      match key c.text with
      | Some (("intent" | "about"), r) when r <> "" -> Reader.leaf sink c
      | Some ("reader can", r) when r = "" <> (c.children = []) ->
          tasks :=
            if r <> "" then [ (r, c.line) ]
            else
              List.map
                (fun (x : Source.node) ->
                  Reader.leaf sink x;
                  (x.text, x.line))
                c.children
      | Some ("subject", r) when drop "data " r <> None ->
          Reader.leaf sink c;
          data := Some (Option.get (drop "data " r), c.line)
      | Some ("view state", "") ->
          states :=
            List.filter_map
              (fun (s : Source.node) ->
                Reader.leaf sink s;
                match key s.text with
                | Some (k, r) when drop_end ", if any" r <> None -> (
                    let r = Option.get (drop_end ", if any" r) in
                    let d holds = Some { state = k; holds; at = s.line } in
                    match (drop "an ending of the " r, drop "the " r) with
                    | Some what, _ -> d (An_ending what)
                    | _, Some g -> d (Given g)
                    | _ -> (
                        let r = without_article r in
                        match cut " of the " r with
                        | Some (t, o) -> d (A_record (t, Some o))
                        | None -> d (A_record (r, None))))
                | _ ->
                    Reader.unread sink s
                      "as \"NAME: a RECORD, if any\", \"a RECORD of the NAME, \
                       if any\", \"an ending of the ASKING, if any\" or \"the \
                       RECORD ENDING, if any\"";
                    None)
              c.children
      | Some ("a column, top to bottom", "") ->
          controls := List.filter_map (control sink) c.children
      | Some ("expect", "") -> expect := c.children
      | Some (k, "") when drop "expect, with " k <> None ->
          with_set := Some (Option.get (drop "expect, with " k), c.line);
          expect := c.children
      | Some (k, r)
        when Option.bind (drop "when " k) (drop_end " changes") <> None -> (
          Reader.leaf sink c;
          let s =
            Option.get (Option.bind (drop "when " k) (drop_end " changes"))
          in
          match (drop_end " are cleared" r, drop_end " is cleared" r) with
          | Some l, _ | _, Some l -> clears := (s, list_of l, c.line) :: !clears
          | _ ->
              Reader.unread sink c "as \"when NAME changes: NAME is cleared\"")
      | _ -> Reader.unread sink c "in a form")
    n.children;
  List.iter
    (fun (x : Source.node) ->
      match key x.text with
      | Some (k, "") when k = "at first" || drop "when " k <> None ->
          List.iter (Reader.leaf sink) x.children
      | _ -> Reader.unread sink x "as \"at first:\" or \"when ...:\" by a form")
    !expect;
  Reader.named_twice sink "view states"
    (List.map (fun s -> (s.state, s.at)) !states);
  Reader.named_twice sink "controls"
    (List.map (fun c -> (control_name c, c.line)) !controls);
  {
    name;
    file;
    line = n.line;
    data = !data;
    states = !states;
    controls = !controls;
    clears = List.rev !clears;
    with_set = !with_set;
    expect = !expect;
    tasks = !tasks;
  }

(* ---- The form as it stands at one moment ---- *)

type value =
  | Record of string * Records.row  (** a type, and one record of it *)
  | Ended of string
  | Handed of string * string option
      (** a type, and what identifies the record, when it was said *)

type context = {
  form : t;
  model : Records.t;
  rows : (string * Records.row list) list;  (** by type *)
  operation : Records.operation option;
}

type view = (string * value) list
(** The view states that have a value. *)

let kind_of (m : Records.t) k =
  List.find_opt (fun (x : Records.kind) -> x.kind = k) m.kinds

let identity ctx kind =
  Option.bind (kind_of ctx.model kind) (fun (k : Records.kind) -> k.identified)

let is_present (v : view) (c : control) =
  match c.present with None -> true | Some s -> List.mem_assoc s v

let say_term ctx (v : view) (row : Records.row) = function
  | Literal s -> s
  | Name f -> Option.value ~default:"" (List.assoc_opt f row)
  | Of_thing (s, f) -> (
      match List.assoc_opt s v with
      | Some (Record (_, r)) -> Option.value ~default:"" (List.assoc_opt f r)
      | Some (Handed (k, Some id)) when identity ctx k = Some f -> id
      | _ -> "(" ^ f ^ ")")
  | _ -> ""

let say ctx v row terms = String.concat "" (List.map (say_term ctx v row) terms)

(** The field of one type of record that holds a record of another. *)
let pointing (k : Records.kind) target =
  List.filter (fun (f : Records.field) -> f.points_to = Some target) k.fields

let offered ctx (v : view) (c : choice) =
  let rows = Option.value ~default:[] (List.assoc_opt c.offers ctx.rows) in
  let rows =
    match c.of_state with
    | None -> rows
    | Some s -> (
        match (List.assoc_opt s v, kind_of ctx.model c.offers) with
        | Some (Record (t, r)), Some k -> (
            match (pointing k t, identity ctx t) with
            | [ f ], Some id ->
                List.filter
                  (fun x ->
                    List.assoc_opt f.field x = List.assoc_opt id r
                    && List.mem_assoc id r)
                  rows
            | _ -> [])
        | _ -> [])
  in
  match c.by with
  | None -> rows
  | Some f ->
      List.stable_sort
        (fun a b -> compare (List.assoc_opt f a) (List.assoc_opt f b))
        rows

let text_of ctx (v : view) = function
  | Always t -> say ctx v [] t
  | By_result (s, l) -> (
      match List.assoc_opt s v with
      | Some (Ended e) -> (
          match List.find_opt (fun (x, _, _) -> x = e) l with
          | Some (_, t, _) -> say ctx v [] t
          | None -> "")
      | _ -> "")

(** Taking values away, and what that takes away in turn: a view state that is
    cleared has changed. *)
let rec cleared form (v : view) changed =
  let gone =
    List.concat_map (fun (s, l, _) -> if s = changed then l else []) form.clears
    |> List.filter (fun s -> List.mem_assoc s v)
  in
  List.fold_left
    (fun v s ->
      if List.mem_assoc s v then cleared form (List.remove_assoc s v) s else v)
    v gone

let set form (v : view) s x =
  if List.assoc_opt s v = Some x then v
  else (s, x) :: List.remove_assoc s (cleared form v s)

let choose ctx (v : view) state wanted : (view, string) result =
  match
    List.find_map
      (fun (c : control) ->
        match c.what with
        | Choice (s, ch) when s = state -> Some (c, ch)
        | _ -> None)
      ctx.form.controls
  with
  | None -> Error (Printf.sprintf "There is no choice of %s." state)
  | Some ((c : control), _) when not (is_present v c) ->
      Error
        (Printf.sprintf
           "The choice of %s is not present, so %s cannot be chosen." state
           wanted)
  | Some (_, ch) -> (
      let said =
        List.filter_map (function Name f -> Some f | _ -> None) ch.each
        @ Option.to_list (identity ctx ch.offers)
      in
      let rows = offered ctx v ch in
      match
        List.filter
          (fun r -> List.exists (fun (f, x) -> x = wanted && List.mem f said) r)
          rows
      with
      | [ r ] -> Ok (set ctx.form v state (Record (ch.offers, r)))
      | [] ->
          Error
            (Printf.sprintf "The choice of %s does not offer %s." state wanted)
      | l ->
          Error
            (Printf.sprintf "%d of the %ss offered are %s. Say which."
               (List.length l) state wanted))

let press ctx (v : view) ending giving : (view, string) result =
  match
    List.find_map
      (fun (c : control) ->
        match c.what with Button b -> Some (c, b.enabled, b.asks) | _ -> None)
      ctx.form.controls
  with
  | None -> Error "There is no button."
  | Some (c, _, _) when not (is_present v c) ->
      Error "The button is not present."
  | Some (_, Some s, _) when not (List.mem_assoc s v) ->
      Error "The button is not enabled, so it cannot be pressed."
  | Some (_, _, asks) -> (
      match (asks, ctx.operation) with
      | Some a, Some op -> (
          let ordinary = match op.ends with e :: _ -> Some e | [] -> None in
          match (ending, op.ends) with
          | None, _ :: _ :: _ ->
              Error
                (Printf.sprintf
                   "Say how it ends, as in \"the button is pressed, ending \
                    %s\". It can end: %s."
                   (List.hd op.ends) (list op.ends))
          | Some e, l when not (List.mem e l) ->
              Error
                (Printf.sprintf "\"%s\" does not end \"%s\".%s" op.sentence e
                   (if l = [] then "" else " It can end: " ^ list l ^ "."))
          | _ -> (
              let e = if ending = None then ordinary else ending in
              match (op.gives, giving) with
              | None, Some _ ->
                  Error (Printf.sprintf "\"%s\" gives nothing." op.sentence)
              | _, Some _ when e <> ordinary ->
                  Error
                    (Printf.sprintf "Nothing is given when it ends \"%s\"."
                       (Option.value ~default:"" e))
              | _ ->
                  (* What was there from an earlier press goes. *)
                  let drop_ s v =
                    match s with
                    | Some s -> cleared ctx.form (List.remove_assoc s v) s
                    | None -> v
                  in
                  let v = drop_ a.result (drop_ a.gives_to v) in
                  let v =
                    match (a.gives_to, op.gives) with
                    | Some s, Some k when e = ordinary ->
                        (s, Handed (k, giving)) :: v
                    | _ -> v
                  in
                  Ok
                    (match (a.result, e) with
                    | Some s, Some e -> (s, Ended e) :: v
                    | _ -> v)))
      | _ -> Error "Pressing the button does nothing.")

(** [customer is Ana Lima], [the button is pressed, ending booked, giving J-6],
    and several with [and] between. *)
let rec act ctx (v : view) s : (view, string) result =
  let one s v =
    match cut "the button is pressed" s with
    | Some ("", rest) -> (
        match split ", " rest with
        | [ "" ] -> press ctx v None None
        | "" :: [ e ] when drop "ending " e <> None ->
            press ctx v (drop "ending " e) None
        | "" :: [ e; g ]
          when drop "ending " e <> None && drop "giving " g <> None ->
            press ctx v (drop "ending " e) (drop "giving " g)
        | "" :: [ g ] when drop "giving " g <> None ->
            press ctx v None (drop "giving " g)
        | _ ->
            Error
              (Printf.sprintf
                 "\"%s\" cannot be read as a press by this version." s))
    | _ -> (
        match cut " is " s with
        | Some (state, x) -> choose ctx v (without_article state) x
        | None ->
            Error
              (Printf.sprintf
                 "\"%s\" cannot be read as something a viewer does by this \
                  version."
                 s))
  in
  match cut " and the button is pressed" s with
  | Some (a, rest) ->
      Result.bind (act ctx v a) (fun v ->
          one ("the button is pressed" ^ rest) v)
  | None -> one s v

(* ---- Checking ---- *)

(** The words of an asking against an operation's sentence: the view state that
    stands in each slot, with the type it takes. *)
let fits (op : Records.operation) asked =
  let rec go acc s = function
    | [] -> if s = "" then Some (List.rev acc) else None
    | Records.Said w :: r ->
        let n = String.length w in
        if String.length s >= n && String.sub s 0 n = w then
          go acc (String.sub s n (String.length s - n)) r
        else None
    | Slot t :: r -> (
        let upto =
          match r with
          | Said w :: _ ->
              let n = String.length w in
              let rec find i =
                if i + n > String.length s then None
                else if String.sub s i n = w then Some i
                else find (i + 1)
              in
              find 0
          | _ -> Some (String.length s)
        in
        match upto with
        | None -> None
        | Some i -> (
            match drop "the " (String.sub s 0 i) with
            | Some name ->
                go ((t, name) :: acc) (String.sub s i (String.length s - i)) r
            | None -> None))
  in
  Option.bind op.pieces (go [] asked)

let distinct = System.distinct

let check sink (f : t) (m : Records.t) : Records.operation option * string list
    =
  let say line fmt = Reader.problem sink line fmt in
  let remarks = ref [] in
  let state s = List.find_opt (fun x -> x.state = s) f.states in
  let known line s =
    if state s = None then
      say line "There is no view state \"%s\". There is: %s." s
        (list (List.map (fun x -> x.state) f.states))
  in
  let kind line k =
    let r = kind_of m k in
    if r = None then
      say line "%s has no \"%s\". It has: %s." m.name k
        (list (List.map (fun (x : Records.kind) -> x.kind) m.kinds));
    r
  in
  let field line (k : Records.kind) name =
    match
      List.find_opt (fun (x : Records.field) -> x.field = name) k.fields
    with
    | None ->
        say line "A %s has no \"%s\". It has: %s." k.kind name
          (list (List.map (fun (x : Records.field) -> x.field) k.fields))
    | Some { if_any = true; _ } ->
        say line
          "A %s may have no %s, and nothing says what is said then. That \
           cannot be read by this version."
          k.kind name
    | Some _ -> ()
  in
  (* The operation *)
  let asks =
    List.find_map
      (fun (c : control) -> match c.what with Button b -> b.asks | _ -> None)
      f.controls
  in
  let operation, slots =
    match asks with
    | None -> (None, [])
    | Some a -> (
        match
          List.filter_map
            (fun op -> Option.map (fun s -> (op, s)) (fits op a.sentence))
            m.operations
        with
        | [ (op, slots) ] -> (Some op, slots)
        | [] ->
            say a.ask_line
              "\"%s\" is no operation of %s that this version can ask for. Its \
               operations are: %s."
              a.sentence m.name
              (list
                 (List.map
                    (fun (o : Records.operation) -> "\"" ^ o.sentence ^ "\"")
                    m.operations));
            (None, [])
        | l ->
            say a.ask_line "\"%s\" could be any of %d operations of %s."
              a.sentence (List.length l) m.name;
            (None, []))
  in
  (* View states, and what gives each its value *)
  let controls_of s =
    List.exists
      (fun (c : control) ->
        match c.what with Choice (x, _) -> x = s | _ -> false)
      f.controls
  in
  let ordinary =
    match operation with Some { ends = e :: _; _ } -> Some e | _ -> None
  in
  List.iter
    (fun s ->
      match s.holds with
      | A_record (k, owner) ->
          (match (kind s.at k, owner) with
          | Some k, Some o -> (
              known s.at o;
              match state o with
              | Some { holds = A_record (t, _); _ } ->
                  (match pointing k t with
                  | [ _ ] -> ()
                  | [] -> say s.at "A %s does not hold a %s." k.kind t
                  | l ->
                      say s.at
                        "A %s holds a %s in %d fields: %s. Which is meant \
                         cannot be read by this version."
                        k.kind t (List.length l)
                        (list (List.map (fun (x : Records.field) -> x.field) l)));
                  let v = [ (o, Ended ""); (s.state, Ended "") ] in
                  if List.mem_assoc s.state (cleared f v o) then
                    say s.at
                      "When %s changes, %s stays, and could be of another %s. \
                       Say \"when %s changes: %s is cleared\"."
                      o s.state t o s.state
              | Some _ -> say s.at "%s is not a record." o
              | None -> ())
          | _ -> ());
          if not (controls_of s.state) then
            say s.at "Nothing lets the viewer choose %s." s.state
      | An_ending _ ->
          if Option.bind asks (fun a -> a.result) <> Some s.state then
            say s.at "Nothing makes %s how an operation ended." s.state
      | Given g -> (
          if Option.bind asks (fun a -> a.gives_to) <> Some s.state then
            say s.at "No operation gives the %s." s.state
          else
            match operation with
            | Some { gives = Some k; sentence; _ } -> (
                match (drop k g, ordinary) with
                | Some "", _ -> ()
                | Some e, Some o when e = o -> ()
                | _ ->
                    say s.at "\"%s\" gives a %s%s, and this says \"the %s\"."
                      sentence k
                      (match ordinary with
                      | Some o -> " when it ends \"" ^ o ^ "\""
                      | None -> "")
                      g)
            | Some { gives = None; sentence; _ } ->
                say s.at "\"%s\" gives nothing." sentence
            | None -> ()))
    f.states;
  (* What an asking sets, and what it needs *)
  let button =
    List.find_opt
      (fun (c : control) -> match c.what with Button _ -> true | _ -> false)
      f.controls
  in
  Option.iter
    (fun a ->
      Option.iter (known a.ask_line) a.result;
      Option.iter (known a.ask_line) a.gives_to;
      (match Option.bind a.result state with
      | Some { holds = An_ending _; _ } | None -> ()
      | Some s -> say a.ask_line "%s does not hold how something ended." s.state);
      (match Option.bind a.gives_to state with
      | Some { holds = Given _; _ } | None -> ()
      | Some s ->
          say a.ask_line "%s does not hold what the operation gives." s.state);
      let sure =
        match button with
        | Some { what = Button b; present; _ } ->
            List.filter_map Fun.id [ b.enabled; present ]
        | _ -> []
      in
      List.iter
        (fun (t, name) ->
          known a.ask_line name;
          match state name with
          | Some { holds = A_record (k, _); _ } ->
              if k <> t then
                say a.ask_line "The operation takes a %s, and %s is a %s." t
                  name k
              else if not (List.mem name sure) then
                say a.ask_line
                  "The button can be pressed when there is no %s. Say \
                   \"enabled when %s is chosen\"."
                  name name;
              (* an answer left standing beside another choice *)
              List.iter
                (fun s ->
                  if
                    List.mem_assoc s
                      (cleared f [ (name, Ended ""); (s, Ended "") ] name)
                  then
                    remarks :=
                      Printf.sprintf
                        "When %s changes, %s stays as it was for the one \
                         before."
                        name s
                      :: !remarks)
                (List.filter_map Fun.id [ a.result; a.gives_to ])
          | Some _ -> say a.ask_line "%s is not a record." name
          | None -> ())
        slots)
    asks;
  (* The endings: each is to be seen (V4) *)
  (match (asks, operation) with
  | Some a, Some op when op.ends <> [] ->
      let covered =
        List.concat_map
          (fun (c : control) ->
            match (c.what, a.result) with
            | Words (By_result (r, l)), Some s when r = s ->
                List.map (fun (e, _, _) -> e) l
            | Words (Always _), Some s when c.present = Some s -> op.ends
            | _ -> [])
          f.controls
      in
      if a.result = None then
        say a.ask_line
          "\"%s\" can end: %s. Say what holds how it ended, as in \"result \
           becomes how it ended\"."
          op.sentence (list op.ends)
      else
        List.iter
          (fun e ->
            if not (List.mem e covered) then
              say a.ask_line
                "\"%s\" can end \"%s\", and nothing says what is seen then."
                op.sentence e)
          op.ends
  | _ -> ());
  (* Controls *)
  List.iter
    (fun (c : control) ->
      Option.iter (known c.line) c.present;
      let terms ?ending line l =
        List.iter
          (function
            | Literal _ -> ()
            | Of_thing (s, x) -> (
                known line s;
                match state s with
                | Some { holds = A_record (k, _); _ } ->
                    if c.present <> Some s then
                      say line
                        "This can be seen when there is no %s. Say \"present \
                         when %s is chosen\"."
                        s s;
                    Option.iter (fun k -> field line k x) (kind_of m k)
                | Some { holds = Given _; _ } -> (
                    (match (ending, ordinary) with
                    | Some e, Some o when e <> o ->
                        say line "The %s is given only when it ends \"%s\"." s o
                    | None, _ when c.present <> Some s ->
                        say line
                          "This can be seen when there is no %s. Say \"present \
                           when there is a %s\"."
                          s s
                    | _ -> ());
                    match Option.bind operation (fun o -> o.gives) with
                    | Some k ->
                        Option.iter
                          (fun (k : Records.kind) ->
                            field line k x;
                            if k.identified <> Some x then
                              say line
                                "The %s's %s cannot be read by this version, \
                                 which does not run the operation. It knows \
                                 what identifies the %s."
                                s x s)
                          (kind_of m k)
                    | None -> ())
                | Some { holds = An_ending _; _ } ->
                    say line "%s is an ending, and has no %s." s x
                | None -> ())
            | _ ->
                say line
                  "This cannot be read as what a form says by this version. It \
                   reads words in quotes and \"the NAME's FIELD\".")
          l
      in
      match c.what with
      | Choice (s, ch) -> (
          known c.line s;
          let k =
            List.find_opt
              (fun (x : Records.kind) -> x.plural = ch.offers)
              m.kinds
          in
          match (k, state s) with
          | None, _ ->
              say c.line "%s has no \"%s\". It has: %s." m.name ch.offers
                (list (List.map (fun (x : Records.kind) -> x.plural) m.kinds))
          | Some k, Some { holds = A_record (t, owner); _ } -> (
              if t <> k.kind then
                say c.line "%s is a %s, and this offers %s." s t ch.offers;
              if owner <> ch.of_state then
                say c.line "%s is a %s%s, and this offers %s%s." s t
                  (match owner with Some o -> " of the " ^ o | None -> "")
                  ch.offers
                  (match ch.of_state with
                  | Some o -> " of the " ^ o
                  | None -> " of any");
              (match ch.of_state with
              | Some o when c.present <> Some o ->
                  say c.line
                    "This can be seen when there is no %s to offer %s of. Say \
                     \"present when %s is chosen\"."
                    o ch.offers o
              | _ -> ());
              Option.iter (field c.line k) ch.by;
              List.iter
                (function
                  | Literal _ -> ()
                  | Name x -> field c.line k x
                  | _ ->
                      say c.line
                        "What each says cannot be read by this version, but \
                         for fields and words in quotes.")
                ch.each;
              match k.identified with
              | Some i when not (List.mem (Name i) ch.each) ->
                  remarks :=
                    Printf.sprintf
                      "Two %s could read the same: what tells them apart is \
                       %s, which the choice does not say."
                      ch.offers i
                    :: !remarks
              | _ -> ())
          | _, Some _ -> say c.line "%s is not a record to choose." s
          | _, None -> ())
      | Button b -> Option.iter (known c.line) b.enabled
      | Words (Always l) -> terms c.line l
      | Words (By_result (s, l)) ->
          known c.line s;
          if c.present <> Some s then
            say c.line
              "This can be seen when there is no %s, with nothing to say. Say \
               \"present when there is a %s\"."
              s s;
          (match state s with
          | Some { holds = An_ending _; _ } | None -> ()
          | Some _ -> say c.line "%s is not how something ended." s);
          Reader.named_twice sink "endings"
            (List.map (fun (e, _, l) -> (e, l)) l);
          List.iter
            (fun (e, t, line) ->
              (match operation with
              | Some op when not (List.mem e op.ends) ->
                  say line "\"%s\" does not end \"%s\". It can end: %s."
                    op.sentence e (list op.ends)
              | _ -> ());
              terms ~ending:e line t)
            l)
    f.controls;
  List.iter (fun (s, l, line) -> List.iter (known line) (s :: l)) f.clears;
  (operation, List.rev !remarks)

(** What [reader can:] says, against the controls. What cannot be read as a task
    is given back. *)
let tasks sink (f : t) (m : Records.t) (op : Records.operation option) =
  let say line fmt = Reader.problem sink line fmt in
  let asked =
    List.filter_map
      (fun c ->
        match c.what with
        | Button { asks = Some a; _ } -> Some a.sentence
        | _ -> None)
      f.controls
  in
  let chosen name =
    List.exists
      (fun s ->
        (match s.holds with
          | A_record (_, Some o) ->
              name = s.state || name = s.state ^ " of the " ^ o
          | _ -> name = s.state)
        && List.exists
             (fun c ->
               match c.what with Choice (x, _) -> x = s.state | _ -> false)
             f.controls)
      f.states
  in
  let ended what line =
    match List.find_opt (fun s -> s.holds = An_ending what) f.states with
    | None ->
        say line
          "A reader cannot tell how the %s ended: no view state is \"an ending \
           of the %s\"."
          what what
    | Some s ->
        let rec same = function
          | (e, t, _) :: rest -> (
              match List.find_opt (fun (_, u, _) -> u = t) rest with
              | Some (x, _, _) -> Some (e, x)
              | None -> same rest)
          | [] -> None
        in
        let told =
          List.filter_map
            (fun c ->
              match c.what with
              | Words (By_result (r, l)) when r = s.state -> Some (same l)
              | _ -> None)
            f.controls
        in
        let many =
          match op with Some o -> List.length o.ends > 1 | None -> false
        in
        if told = [] && many then
          say line
            "A reader cannot tell how the %s ended: nothing says it by %s." what
            s.state
        else if told <> [] && not (List.mem None told) then
          Option.iter
            (fun (a, b) ->
              say line
                "A reader cannot tell how the %s ended: the text says the same \
                 for \"%s\" and \"%s\"."
                what a b)
            (List.hd told)
  in
  List.filter
    (fun (t, line) ->
      match
        ( drop "choose " t,
          Option.bind (drop "tell how the " t) (drop_end " ended") )
      with
      | Some name, _ when without_article name <> name ->
          if not (chosen (without_article name)) then
            say line "A reader cannot choose %s: no control offers it." name;
          false
      | _, Some what ->
          ended what line;
          false
      | _ ->
          let is_operation =
            List.exists (fun o -> fits o t <> None) m.operations
          in
          if is_operation && not (List.mem t asked) then
            say line "A reader cannot %s: no button asks for it." t;
          not is_operation)
    f.tasks
  |> List.map fst

(* ---- Expectations ---- *)

let expected ctx (v : view) (n : Source.node) : (unit, string) result =
  let same what wanted got =
    if wanted = got then Ok ()
    else
      Error (Printf.sprintf "%s: expected %s, and there is %s." what wanted got)
  in
  let find name =
    List.find_opt (fun (c : control) -> control_name c = name) ctx.form.controls
  in
  let here name k =
    match find name with
    | None -> Error (Printf.sprintf "There is no %s in the form." name)
    | Some c when not (is_present v c) ->
        Error (Printf.sprintf "The %s is not present." name)
    | Some c -> k c
  in
  let none l = if l = [] then "nothing" else list l in
  let as_set l = List.sort compare l in
  match (key n.text, without_article n.text) with
  | Some ("present", names), _ ->
      let wanted = if names = "nothing" then [] else split ", " names in
      let got =
        List.filter (is_present v) ctx.form.controls |> List.map control_name
      in
      if as_set wanted = as_set got then Ok ()
      else same "present" (none wanted) (none got)
  | Some (k, l), _ when drop_end " offers" k <> None ->
      let name = without_article (Option.get (drop_end " offers" k)) in
      here name (fun (c : control) ->
          match c.what with
          | Choice (_, ch) ->
              let got =
                offered ctx v ch
                |> List.map (fun r ->
                    Option.value ~default:"?"
                      (Option.bind (identity ctx ch.offers) (fun i ->
                           List.assoc_opt i r)))
              in
              let wanted = if l = "nothing" then [] else split ", " l in
              if ch.by = None && as_set wanted = as_set got then Ok ()
              else same k (none wanted) (none got)
          | _ -> Error (Printf.sprintf "The %s offers nothing." name))
  | _, (("button is enabled" | "button is not enabled") as s) ->
      here "button" (fun (c : control) ->
          match c.what with
          | Button { enabled; _ } ->
              let on =
                match enabled with None -> true | Some s -> List.mem_assoc s v
              in
              if on = (s = "button is enabled") then Ok ()
              else
                Error
                  (if on then "The button is enabled."
                   else "The button is not enabled.")
          | _ -> Ok ())
  | _, s when Option.bind (drop "text says " s) quoted <> None ->
      let wanted = Option.get (Option.bind (drop "text says " s) quoted) in
      here "text" (fun (c : control) ->
          match c.what with
          | Words w ->
              same "the text"
                ("\"" ^ wanted ^ "\"")
                ("\"" ^ text_of ctx v w ^ "\"")
          | _ -> Ok ())
  | _ ->
      Error
        (Printf.sprintf
           "\"%s\" cannot be read as something to expect of a form by this \
            version."
           n.text)

(** In order, each [when] following from the view the one before it left (V9).
*)
let expectations sink ctx =
  let held = ref 0 in
  let check v (n : Source.node) =
    match expected ctx v n with
    | Ok () -> incr held
    | Error m -> Reader.problem sink n.line "%s" m
  in
  ignore
    (List.fold_left
       (fun v (n : Source.node) ->
         match v with
         | None -> None
         | Some v -> (
             match Option.bind (key n.text) (fun (k, _) -> drop "when " k) with
             | None ->
                 List.iter (check []) n.children;
                 Some v
             | Some what -> (
                 match act ctx v what with
                 | Ok v ->
                     List.iter (check v) n.children;
                     Some v
                 | Error m ->
                     (* what follows would follow from a view never reached *)
                     Reader.problem sink n.line "%s" m;
                     None)))
       (Some []) ctx.form.expect);
  !held

(* ---- The report ---- *)

let unsaid (f : t) (m : Records.t) (op : Records.operation option) =
  let said =
    List.concat_map
      (fun (c : control) ->
        let of_terms =
          List.filter_map (function
            | Of_thing (s, x) ->
                List.find_opt (fun y -> y.state = s) f.states
                |> Fun.flip Option.bind (fun s ->
                    match s.holds with
                    | A_record (k, _) -> Some (k, x)
                    | Given _ ->
                        Option.bind op (fun (o : Records.operation) ->
                            Option.map (fun k -> (k, x)) o.gives)
                    | An_ending _ -> None)
            | _ -> None)
        in
        match c.what with
        | Choice (_, ch) -> (
            match
              List.find_opt
                (fun (k : Records.kind) -> k.plural = ch.offers)
                m.kinds
            with
            | None -> []
            | Some k -> (
                (k.kind, "")
                :: List.filter_map
                     (function Name x -> Some (k.kind, x) | _ -> None)
                     ch.each
                @
                match
                  Option.bind ch.of_state (fun s ->
                      List.find_opt (fun x -> x.state = s) f.states)
                with
                | Some { holds = A_record (t, _); _ } ->
                    List.map
                      (fun (x : Records.field) -> (k.kind, x.field))
                      (pointing k t)
                | _ -> []))
        | Words (Always l) -> of_terms l
        | Words (By_result (_, l)) ->
            List.concat_map (fun (_, t, _) -> of_terms t) l
        | Button _ -> [])
      f.controls
  in
  let used, unused =
    List.partition
      (fun (k : Records.kind) -> List.mem_assoc k.kind said)
      m.kinds
  in
  List.filter_map
    (fun (k : Records.kind) ->
      match
        List.filter
          (fun (x : Records.field) -> not (List.mem (k.kind, x.field) said))
          k.fields
      with
      | [] -> None
      | l ->
          Some
            (Printf.sprintf "Nothing shows the %s's %s." k.kind
               (list (List.map (fun (x : Records.field) -> x.field) l))))
    used
  @
  if unused = [] then []
  else
    [
      Printf.sprintf "Nothing shows these records: %s."
        (list (List.map (fun (k : Records.kind) -> k.plural) unused));
    ]

let chosen ctx =
  let f = ctx.form in
  List.concat_map
    (fun (c : control) ->
      match c.what with
      | Choice (s, ch) ->
          [
            Printf.sprintf
              "the choice of %s: a list, all of it in view, headed \"%s\"" s s;
          ]
          @
          if ch.by = None then
            [ Printf.sprintf "%s in the order the records have" ch.offers ]
          else []
      | _ -> [])
    f.controls
  @ [ "a button that is not enabled is paler" ]
  @
  match (f.with_set, ctx.model.sets) with
  | None, s :: _ -> [ Printf.sprintf "the records of \"%s\"" s.set ]
  | _ -> []

(** The model, the records and the operation, for a form without problems. *)
let run (library : Library.t) (e : Library.entry) :
    Check.report * context option =
  let own = { Reader.file = e.file; problems = [] } in
  let theirs = ref [] in
  let f = read own e.file e.name e.node in
  let report ?(remarks = []) ?(chosen = []) ?(held = 0) () : Check.report =
    {
      name = e.name;
      what = "a form";
      problems = own.problems @ !theirs;
      remarks;
      chosen;
      held;
    }
  in
  let model =
    match f.data with
    | None ->
        Reader.problem own f.line
          "A form without \"subject: data NAME\" cannot be read by this \
           version.";
        None
    | Some (name, line) -> (
        match
          List.filter (fun (s : Library.system) -> s.system = name) library.data
        with
        | [ d ] ->
            let sink = { Reader.file = d.from; problems = [] } in
            let m = Records.read sink d.from name d.nodes in
            theirs := sink.problems;
            Some m
        | [] ->
            Reader.problem own line
              "No data model is called \"%s\" in the files beside this one.%s"
              name
              (Library.unread_among library ".data");
            None
        | l ->
            Reader.problem own line
              "\"%s\" is the name of more than one data model, in %s." name
              (list (List.map (fun (s : Library.system) -> s.from) l));
            None)
  in
  match model with
  | None -> (report (), None)
  | Some m ->
      (* what cannot be read is said, and not what would follow from it *)
      let readable = own.problems = [] && !theirs = [] in
      let operation, remarks = if readable then check own f m else (None, []) in
      let unread =
        if own.problems = [] && !theirs = [] then tasks own f m operation
        else []
      in
      let remarks = remarks @ Tasks.unchecked Tasks.of_a_form unread in
      let set =
        match f.with_set with
        | Some (s, line) -> (
            match List.find_opt (fun (x : Records.set) -> x.set = s) m.sets with
            | Some x -> Some x
            | None ->
                Reader.problem own line
                  "%s has no examples called \"%s\". It has: %s." m.name s
                  (list (List.map (fun (x : Records.set) -> x.set) m.sets));
                None)
        | None -> List.nth_opt m.sets 0
      in
      let rows =
        match set with
        | None -> []
        | Some set ->
            let sink = { Reader.file = m.file; problems = [] } in
            let used =
              List.filter_map
                (fun s ->
                  match s.holds with
                  | A_record (k, _) -> kind_of m k
                  | _ -> None)
                f.states
              |> distinct
            in
            let r =
              List.map
                (fun (k : Records.kind) -> (k.plural, Records.rows sink set k))
                used
            in
            theirs := !theirs @ sink.problems;
            r
      in
      (* From here a choice offers a type, by its own name. *)
      let named p =
        match
          List.find_opt (fun (k : Records.kind) -> k.plural = p) m.kinds
        with
        | Some k -> k.kind
        | None -> p
      in
      let ctx =
        {
          form =
            {
              f with
              controls =
                List.map
                  (fun (c : control) ->
                    match c.what with
                    | Choice (s, ch) ->
                        {
                          c with
                          what = Choice (s, { ch with offers = named ch.offers });
                        }
                    | _ -> c)
                  f.controls;
            };
          model = m;
          rows = List.map (fun (p, r) -> (named p, r)) rows;
          operation;
        }
      in
      if own.problems <> [] || !theirs <> [] then
        ( report
            ~remarks:
              (if f.expect = [] then []
               else [ "What is expected was not tried, as there are problems." ])
            (),
          None )
      else
        let held = expectations own ctx in
        ( report
            ~remarks:(remarks @ unsaid f m operation)
            ~chosen:(chosen { ctx with form = f })
            ~held (),
          if own.problems = [] then Some ctx else None )

(* ---- Drawing ---- *)

let draw ctx (v : view) =
  let b = Buffer.create 4096 in
  let out fmt = Printf.ksprintf (fun s -> Buffer.add_string b (s ^ "\n")) fmt in
  let write ?(size = 13) ?(bold = false) ?(anchor = "start") ?(fill = "#222") x
      y s =
    out
      "<text x=\"%.1f\" y=\"%.1f\" font-size=\"%d\"%s text-anchor=\"%s\" \
       fill=\"%s\">%s</text>"
      x y size
      (if bold then " font-weight=\"bold\"" else "")
      anchor fill (Svg.escape s)
  in
  let controls = List.filter (is_present v) ctx.form.controls in
  let lines c =
    match c.what with
    | Choice (_, ch) ->
        List.map (fun r -> (r, say ctx v r ch.each)) (offered ctx v ch)
    | _ -> []
  in
  let wide = Layout.wide in
  let width =
    List.fold_left
      (fun w c ->
        Float.max w
          (match c.what with
          | Choice (s, _) ->
              List.fold_left
                (fun w (_, t) -> Float.max w (wide 13 t +. 50.))
                (wide ~bold:true 13 s) (lines c)
          | Button { label; _ } -> wide ~bold:true 13 label +. 36.
          | Words w -> wide 13 (text_of ctx v w)))
      260. controls
  in
  let y = ref 20. in
  List.iter
    (fun (c : control) ->
      (match c.what with
      | Choice (s, _) ->
          write ~bold:true 20. (!y +. 12.) s;
          y := !y +. 20.;
          let l = lines c in
          let h = Float.max 26. (26. *. float_of_int (List.length l)) in
          out
            "<rect x=\"20\" y=\"%.1f\" width=\"%.1f\" height=\"%.1f\" rx=\"4\" \
             fill=\"white\" stroke=\"#999\"/>"
            !y width h;
          if l = [] then write ~fill:"#777" 30. (!y +. 17.) "none";
          List.iteri
            (fun i (r, t) ->
              let top = !y +. (26. *. float_of_int i) in
              let on =
                match List.assoc_opt s v with
                | Some (Record (_, x)) -> x = r
                | _ -> false
              in
              if on then
                out
                  "<rect x=\"21\" y=\"%.1f\" width=\"%.1f\" height=\"24\" \
                   rx=\"3\" fill=\"#dbe6f3\"/>"
                  (top +. 1.) (width -. 2.);
              out
                "<circle cx=\"36\" cy=\"%.1f\" r=\"5.5\" fill=\"white\" \
                 stroke=\"#555\"/>"
                (top +. 13.);
              if on then
                out "<circle cx=\"36\" cy=\"%.1f\" r=\"3\" fill=\"#3b6ea5\"/>"
                  (top +. 13.);
              write 50. (top +. 17.) t)
            l;
          y := !y +. h
      | Button { label; enabled; _ } ->
          let on =
            match enabled with None -> true | Some s -> List.mem_assoc s v
          in
          let w = wide ~bold:true 13 label +. 36. in
          out
            "<rect x=\"20\" y=\"%.1f\" width=\"%.1f\" height=\"32\" rx=\"5\" \
             fill=\"%s\" stroke=\"%s\"/>"
            !y w
            (if on then "#3b6ea5" else "#f2f2f2")
            (if on then "#2b5580" else "#ccc");
          write ~bold:true ~anchor:"middle"
            ~fill:(if on then "white" else "#999")
            (20. +. (w /. 2.))
            (!y +. 21.) label;
          y := !y +. 32.
      | Words w ->
          write 20. (!y +. 12.) (text_of ctx v w);
          y := !y +. 16.);
      y := !y +. 18.)
    controls;
  let w = width +. 40. in
  Printf.sprintf
    "<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 %.0f %.0f\" \
     width=\"%.0f\" height=\"%.0f\" font-family=\"Helvetica, Arial, \
     sans-serif\" role=\"img\" aria-label=\"%s\">\n\
     <rect width=\"100%%\" height=\"100%%\" fill=\"white\"/>\n\
     %s</svg>\n"
    w !y w !y (Svg.escape ctx.form.name) (Buffer.contents b)
