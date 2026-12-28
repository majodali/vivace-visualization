(** What is there to be seen, for one state of the view: every mark with the
    values its properties show. No positions and no colours: those are the
    renderer's (Svg). *)

open Model

type mark = {
  shape : shape;
  key : (string * value) option;  (** what it was drawn for *)
  record : record;  (** for a point *)
  shows : (property * string * value) list;  (** with the field shown *)
  text : string;
  ends : (string * string) option;
      (** for an arrow or a line that joins: what it goes from and to *)
  place : place option;
  title : bool;
  arranged : string list;  (** as the element says: [large] *)
  weight : weight;
  children : mark list;
  added : bool;
  tells : string list;  (** the fields it shows, says or goes by itself *)
  fixed : (string * value) list;  (** and for which one value of a field *)
}

(** How a showing is read back: by an axis or a key, by a label, or not. *)
type by = Drawn | Labelled | Left_out

type guide = {
  property : property;
  field : string;
  by : by;
  levels : levels option;
}

type part = {
  part : string;  (** [""] when the visualization is not a combination *)
  table : table;
  marks : mark list;
  guides : guide list;
  responses : response list;
  used : string list;  (** the fields anything shows, says or goes by *)
}

type binding =
  | Field of field
  | Value of field * value
  | Absent  (** a parameter whose argument was refused *)
  | Unset of field  (** a view state with no value now *)
  | Span of field * float * float  (** a view state that holds a range *)

type state = { held : (string * binding) list; step : int }
(** The view state, and the step, counted from 1; 0 when there are none. *)

type env = {
  names : (string * binding) list;
  table : table;
  mutable uses : string list;
  mutable fixed : (string * value) list;
      (** the one value of a field that what is used is for *)
  step : (int * string * (string * string * int) list) option;
      (** its number, name, and values of its own *)
  thing : string option;  (** the kind of thing the mark is for *)
}

(** The same names, among the fields of one kind of thing. What is used there is
    noted as that thing's. *)
let among env thing (t : table) f =
  let inner =
    { env with table = t; uses = []; fixed = []; thing = Some thing }
  in
  let r = f inner in
  env.uses <-
    List.map (fun u -> Printf.sprintf "the %s's %s" thing u) inner.uses
    @ env.uses;
  r

let field_of (t : table) name =
  List.find_opt (fun (f : field) -> f.name = name) t.fields

let describe (f : field) =
  if f.number then f.name ^ " is a number"
  else Printf.sprintf "%s is one of %s" f.name (Words.list f.words)

(** A single value of the subject, as [target: 23]. *)
let single (t : table) name =
  Option.map
    (fun v ->
      ( {
          name;
          words = [];
          number = (match v with Number _ -> true | Word _ -> false);
          ordered = false;
        },
        v ))
    (List.assoc_opt name t.values)

exception Told
(** A problem already said is not said again for what follows from it. *)

let use env f = if not (List.mem f env.uses) then env.uses <- f :: env.uses

(** [minutes of Fitting parts]: a field, and the one value of another that says
    whose. A name of its own comes first. *)
let whose sink env line name =
  let own =
    List.mem_assoc name env.names
    || field_of env.table name <> None
    || List.mem_assoc name env.table.values
  in
  let readings =
    List.concat_map
      (fun (f : field) ->
        match Words.drop (f.name ^ " of ") name with
        | None -> []
        | Some w ->
            List.filter_map
              (fun (g : field) ->
                if List.mem w g.words then Some (f, g, w) else None)
              env.table.fields)
      env.table.fields
  in
  match readings with
  | [] -> None
  | [ r ] when not own -> Some r
  | _ ->
      Reader.problem sink line "\"%s\" can be read in more than one way." name;
      raise Told

let resolve sink env line name =
  match List.assoc_opt name env.names with
  | Some Absent -> raise Told
  | Some b -> b
  | None -> (
      match (field_of env.table name, single env.table name) with
      | Some f, _ -> Field f
      | None, Some (f, v) -> Value (f, v)
      | None, None ->
          Reader.problem sink line "There is no \"%s\" here. There is: %s." name
            (Words.list
               (List.map fst env.names
               @ List.filter
                   (fun n -> not (List.mem_assoc n env.names))
                   (List.map (fun (f : field) -> f.name) env.table.fields
                   @ List.map fst env.table.values)));
          raise Told)

let field sink env line name =
  match resolve sink env line name with
  | Field f ->
      use env f.name;
      f
  | Value _ | Absent | Unset _ | Span _ ->
      Reader.problem sink line
        "\"%s\" is one value here, and a field is needed." name;
      raise Told

let one_value sink env line name =
  match resolve sink env line name with
  | Value (f, v) ->
      use env f.name;
      env.fixed <- (f.name, v) :: env.fixed;
      (f, v)
  | Field _ | Absent | Unset _ | Span _ ->
      Reader.problem sink line
        "\"%s\" is a field here, and one value of it is needed." name;
      raise Told

let within sink env line name records =
  let f, v = one_value sink env line name in
  List.filter (fun r -> get r f.name = Some v) records

(** What a term is for some records, with the field it comes from. *)
let rec value sink env line ~what records term : field * value =
  let single (f : field) records how =
    match
      List.sort_uniq compare (List.filter_map (fun r -> get r f.name) records)
    with
    | [ v ] -> (f, v)
    | [] ->
        Reader.problem sink line "There is no %s for %s%s." f.name what how;
        raise Told
    | vs ->
        Reader.problem sink line
          "%s has %d values of %s%s. Say which, as in \"%s in the ...\"." what
          (List.length vs) f.name how f.name;
        raise Told
  in
  match term with
  | Literal s ->
      ({ name = ""; words = []; number = false; ordered = false }, Word s)
  | Name n when whose sink env line n <> None ->
      let f, g, w = Option.get (whose sink env line n) in
      use env f.name;
      single f
        (List.filter (fun r -> get r g.name = Some (Word w)) env.table.records)
        ""
  | Name n -> (
      match resolve sink env line n with
      | Value (f, v) ->
          use env f.name;
          (f, v)
      | Field f ->
          use env f.name;
          single f records ""
      | Unset _ ->
          Reader.problem sink line "%s has no value in some views." n;
          raise Told
      | Span _ ->
          Reader.problem sink line "%s is a range, and one value is needed." n;
          raise Told
      | Absent -> raise Told)
  | Of_step (v, _) when env.thing = Some "step" ->
      if env.step <> None then begin
        Reader.problem sink line
          "\"the step's %s\" could be the activity's step or the step being \
           viewed. This version cannot tell them apart."
          v;
        raise Told
      end;
      value sink env line ~what records (Name v)
  | Of_thing (thing, f) ->
      if env.thing <> Some thing then begin
        Reader.problem sink line "There is no %s here for \"the %s's %s\"."
          thing thing f;
        raise Told
      end;
      value sink env line ~what records (Name f)
  | Of_step (v, carried) -> (
      match env.step with
      | None ->
          Reader.problem sink line
            "There are no steps here, so there is no step's %s." v;
          raise Told
      | Some (i, name, own) -> (
          let text =
            { name = v; words = []; number = false; ordered = false }
          in
          if
            carried
            && (List.mem_assoc v env.names
               || field_of env.table v <> None
               || List.mem_assoc v env.table.values)
          then begin
            Reader.problem sink line
              "\"%s\" could be the step's or another. Say \"the step's %s\" or \
               \"the %s\"."
              v v v;
            raise Told
          end;
          match v with
          | "number" -> ({ text with number = true }, Number (float_of_int i))
          | "name" -> (text, Word name)
          | _ -> (
              match List.find_opt (fun (k, _, _) -> k = v) own with
              | Some (_, s, _) -> (
                  match Words.quoted s with
                  | Some q -> (text, Word q)
                  | None -> raise Told (* said by Reader *))
              | None ->
                  Reader.problem sink line "The step \"%s\" has no %s." name v;
                  raise Told)))
  | In (m, p) ->
      let f = field sink env line m in
      let _, v = one_value sink env line p in
      single f (within sink env line p records) (" in " ^ show v)
  | Sum (m, p) ->
      let f = field sink env line m in
      if not f.number then begin
        Reader.problem sink line "A sum is of numbers, and %s." (describe f);
        raise Told
      end;
      let records =
        match p with
        | Some p -> within sink env line p records
        | None -> records
      in
      ( f,
        Number
          (List.fold_left
             (fun a r ->
               match get r f.name with Some (Number n) -> a +. n | _ -> a)
             0. records) )

and shown sink env ~what records (s : showing) =
  try
    (* The kind of thing shown is checked before its value is sought. *)
    let f =
      match s.term with
      | Name n -> (
          match resolve sink env s.at n with
          | Field f | Value (f, _) | Unset f | Span (f, _, _) -> Some f
          | Absent -> raise Told)
      | In (m, _) | Sum (m, _) -> Some (field sink env s.at m)
      | Of_thing (_, n) -> field_of env.table n
      | Literal _ | Of_step _ -> None
    in
    let refuse needs f =
      Reader.problem sink s.at "%s shows %s, and %s." (property_name s.property)
        needs
        (match f with Some f -> describe f | None -> "this is a text");
      raise Told
    in
    (match (s.property, f) with
    | (Up | Length | Down | Thickness), Some { number = true; _ } -> ()
    | (Up | Length | Down | Thickness), f -> refuse "a number" f
    | Across, Some { ordered = true; number = false; _ } -> ()
    | Across, f -> refuse "words that have an order" f
    | Colour, Some { number = false; _ } -> ()
    | Colour, f -> refuse "one of a list of words" f
    | (Strength | Outline | Fill | Shape), _ ->
        Reader.problem sink s.at "Say how %s shows it, in levels."
          (property_name s.property);
        raise Told);
    if s.from_zero && (s.property = Across || s.property = Colour) then
      Reader.problem sink s.at "\"from 0\" is for what shows a number.";
    let f, v = value sink env s.at ~what records s.term in
    (match v with
    | Number n when n < 0. ->
        Reader.problem sink s.at
          "%s starts from 0, and %s is %s for %s. This version cannot draw \
           below 0."
          (property_name s.property) f.name (show v) what;
        raise Told
    | _ -> ());
    Some (s.property, f.name, v)
  with Told -> None

(** The level a property shows for one of a list of words, where each word is
    given one. *)
let level_for sink env ~what records (s : showing) given =
  try
    let f, v = value sink env s.at ~what records s.term in
    let p = property_name s.property in
    if f.number then begin
      Reader.problem sink s.at "%s shows one of a list of words, and %s." p
        (describe f);
      raise Told
    end;
    List.iter
      (fun (w, _) ->
        if not (List.mem w f.words) then
          Reader.problem sink s.at "%s, and \"%s\" is none of these."
            (describe f) w)
      given;
    match v with
    | Word w when List.mem_assoc w given ->
        Some (s.property, f.name, Word (List.assoc w given))
    | v ->
        Reader.problem sink s.at "Say what %s is for %s." p (show v);
        raise Told
  with Told -> None

let rank (f : field) v =
  match v with
  | Number n -> n
  | Word w ->
      let rec go i = function
        | [] -> -1.
        | x :: _ when x = w -> float_of_int i
        | _ :: r -> go (i + 1) r
      in
      go 0 f.words

(** The level a property shows on one mark, from the view state. *)
let level sink env (record : record) (s : showing) lv =
  try
    let state =
      match s.term with
      | Name n -> n
      | _ ->
          Reader.problem sink s.at "%s shows a view state, by its name."
            (property_name s.property);
          raise Told
    in
    let at (f : field) =
      use env f.name;
      match get record f.name with
      | Some v -> v
      | None ->
          Reader.problem sink s.at "A mark here has no %s." f.name;
          raise Told
    in
    let picks name =
      match resolve sink env s.at name with
      | Value (f, v) -> at f = v
      | Unset _ -> false
      | _ ->
          Reader.problem sink s.at "%s is not one value, so it picks no mark."
            name;
          raise Told
    in
    let w =
      match lv with
      | For_each _ -> raise Told
      | Inside (a, b) -> (
          match resolve sink env s.at state with
          | Span (f, lo, hi) -> (
              match at f with Number x when lo <= x && x <= hi -> a | _ -> b)
          | _ ->
              Reader.problem sink s.at
                "Inside and outside are for a range, and %s is not one." state;
              raise Told)
      | That (a, b) -> if picks state then a else b
      | When (who, a, cond, v) ->
          if cond <> state then begin
            Reader.problem sink s.at
              "%s shows %s, and what it shows turns on %s."
              (property_name s.property) state cond;
            raise Told
          end;
          let holds =
            match resolve sink env s.at cond with
            | Value (_, Word w) -> w = v
            | _ -> false
          in
          if picks who && holds then a
          else List.find (fun x -> x <> a) (levels_of s.property)
    in
    Some (s.property, state, Word w)
  with Told -> None

let rec marks sink env ~added ~what ~key records (e : element) : mark list =
  let mark ?(record = []) ~what ~key records =
    let uses, fixed = (env.uses, env.fixed) in
    env.uses <- [];
    env.fixed <- [];
    let shows =
      List.filter_map
        (fun (s : showing) ->
          match s.levels with
          | Some (For_each given) -> level_for sink env ~what records s given
          | Some lv -> level sink env record s lv
          | None -> shown sink env ~what records s)
        e.showings
    in
    let text =
      try
        String.concat ""
          (List.map
             (fun t -> show (snd (value sink env e.line ~what records t)))
             e.says)
      with Told -> ""
    in
    let ends =
      let named line f =
        try Some (show (snd (value sink env line ~what records (Name f))))
        with Told -> None
      in
      let find g = List.find_map g e.relations in
      match
        ( find (function From f, l -> named l f | _ -> None),
          find (function To f, l -> named l f | _ -> None),
          match records with
          | [ r ] when List.mem_assoc Joins e.relations ->
              (get r "@one", get r "@other")
          | _ -> (None, None) )
      with
      | Some a, Some b, _ -> Some (a, b)
      | _, _, (Some a, Some b) -> Some (show a, show b)
      | _ -> None
    in
    let tells = env.uses and here = env.fixed in
    env.uses <- uses @ List.filter (fun u -> not (List.mem u uses)) tells;
    env.fixed <- fixed;
    {
      tells;
      fixed =
        (match records with
        | [ r ] -> here @ List.filter (fun (_, v) -> v <> Word "") r
        | _ -> here);
      shape = e.shape;
      ends;
      key;
      record;
      shows;
      text;
      place = e.place;
      title = e.title;
      arranged = e.arranged;
      weight = Plain;
      added;
      children =
        List.concat_map (marks sink env ~added ~what ~key records) e.children;
    }
  in
  let in_order items =
    match e.order with
    | None -> items
    | Some (t, most_first) -> (
        try
          let ranked =
            List.map
              (fun (what, key, records, record) ->
                let f, v = value sink env e.line ~what records t in
                if not (f.number || f.ordered) then begin
                  Reader.problem sink e.line
                    "\"in order of\" needs something in order, and %s."
                    (describe f);
                  raise Told
                end;
                (rank f v, (what, key, records, record)))
              items
          in
          let by (a, _) (b, _) =
            if most_first then compare b a else compare a b
          in
          List.map snd (List.stable_sort by ranked)
        with Told -> items)
  in
  try
    if e.shape = Panel || e.shape = Source_elements then begin
      Reader.problem sink e.line
        "A panel and the source's elements belong in a transformation.";
      raise Told
    end;
    match e.each with
    | Some (Each_thing (thing, _)) when env.thing = None -> (
        match List.assoc_opt thing env.table.things with
        | None ->
            Reader.problem sink e.line
              "\"for each %s\" is for an activity of a system, and the subject \
               is not one."
              thing;
            raise Told
        | Some t -> among env thing t (fun env -> of_things sink env ~added e))
    | _ ->
        let items =
          match e.each with
          | Some (Each_thing (thing, _)) ->
              Reader.problem sink e.line
                "\"for each %s\" cannot be read inside another mark by this \
                 version."
                thing;
              raise Told
          | None -> [ (what, key, records, []) ]
          | Some Each_step ->
              Reader.problem sink e.line
                "\"for each step\" belongs in a transformation.";
              raise Told
          | Some (Each_unit (unit, name)) ->
              let f = field sink env e.line name in
              let count = field sink env e.line (unit ^ "s") in
              if not count.number then begin
                Reader.problem sink e.line
                  "\"each %s\" is for a number of them, and %s." unit
                  (describe count);
                raise Told
              end;
              if f.number || not f.ordered then begin
                Reader.problem sink e.line
                  "The ticks are in order, and %s has none. Say so above the \
                   table, as in \"%s, in order:\"."
                  f.name env.table.table;
                raise Told
              end;
              List.concat_map
                (fun w ->
                  let rs =
                    List.filter (fun r -> get r f.name = Some (Word w)) records
                  in
                  let n =
                    List.fold_left
                      (fun a r ->
                        match get r count.name with
                        | Some (Number n) -> a +. n
                        | _ -> a)
                      0. rs
                  in
                  if n < 0. || not (Float.is_integer n) then begin
                    Reader.problem sink e.line
                      "There is a tick for each %s, and %s has %s %s." unit w
                      (show (Number n)) count.name;
                    raise Told
                  end;
                  if n > 200. then begin
                    Reader.problem sink e.line
                      "This version cannot draw %s ticks for %s."
                      (show (Number n)) w;
                    raise Told
                  end;
                  List.init (int_of_float n) (fun _ ->
                      (w, Some (f.name, Word w), rs, [])))
                f.words
          | Some (Each_item name) -> (
              match env.table.items with
              | Some i when i = name ->
                  use env "position";
                  List.filter_map
                    (fun r ->
                      Option.map
                        (fun v ->
                          use env i;
                          (show v, Some (i, v), [ r ], r))
                        (get r i))
                    records
              | Some i ->
                  Reader.problem sink e.line
                    "Each item of %s is a %s, not a %s." env.table.table i name;
                  raise Told
              | None ->
                  Reader.problem sink e.line
                    "\"one for each %s\" is for a list, and the subject is a \
                     table."
                    name;
                  raise Told)
          | Some (Each name) ->
              let f = field sink env e.line name in
              if f.number then begin
                Reader.problem sink e.line
                  "\"for each\" is for a field of words, and %s." (describe f);
                raise Told
              end;
              List.filter_map
                (fun w ->
                  match
                    List.filter (fun r -> get r f.name = Some (Word w)) records
                  with
                  | [] -> None
                  | rs -> Some (w, Some (f.name, Word w), rs, []))
                f.words
          | Some Each_record ->
              List.map
                (fun r ->
                  let what =
                    Words.list
                      (List.filter_map
                         (function _, Word w -> Some w | _, Number _ -> None)
                         r)
                  in
                  (what, key, [ r ], r))
                records
        in
        List.map
          (fun (what, key, records, record) ->
            let m = mark ~record ~what ~key records in
            match e.each with
            | Some (Each_unit (unit, _)) ->
                { m with tells = (unit ^ "s") :: m.tells }
            | _ -> m)
          (in_order items)
  with Told -> []

(** A mark for each thing of one kind, which [env] is among. *)
and of_things sink env ~added (e : element) : mark list =
  let thing = Option.get env.thing in
  let number r f =
    match get r f with Some (Number n) -> int_of_float n | _ -> 0
  in
  let has_steps r = number r "@last" >= number r "@first" in
  List.concat_map
    (fun r ->
      let name =
        match (thing, get r "@one", get r "@other") with
        | "pair", Some a, Some b -> show a ^ " and " ^ show b
        | _ ->
            let f =
              match thing with
              | "participant" -> "name"
              | "step" -> "words"
              | _ -> "condition"
            in
            Option.fold ~none:"" ~some:show (get r f)
      in
      match e.each with
      | Some (Each_thing (_, With_steps)) when not (has_steps r) -> []
      | Some (Each_thing (_, Without_steps)) when has_steps r -> []
      | _ ->
          if e.shape = Frame && not (has_steps r) then begin
            Reader.problem sink e.line
              "The branch \"%s\" has no steps to go around. Say \"for each \
               branch that has steps\"."
              name;
            []
          end
          else
            marks sink env ~added ~what:name
              ~key:(Some (thing, Word name))
              [ r ] { e with each = None }
            |> List.map (fun m -> { m with record = r }))
    env.table.records

(** One guide for each property shown: a label that says the same term does the
    work of a key or an axis. *)
let rec guides ?(noted = []) env out (es : element list) =
  (* What a note says of its ticks is said beside them. *)
  let noted =
    noted
    @ List.concat_map
        (fun (e : element) ->
          if e.shape = Note && List.mem_assoc Its_ticks e.relations then
            List.concat_map (fun (c : element) -> c.says) e.children
          else [])
        es
  in
  List.concat_map
    (fun (e : element) ->
      let env =
        match e.each with
        | Some (Each_thing (thing, _)) -> (
            match List.assoc_opt thing env.table.things with
            | Some t -> { env with table = t; thing = Some thing }
            | None -> env)
        | _ -> env
      in
      let said =
        (if e.shape = Tick then noted else [])
        @ List.concat_map (fun (c : element) -> c.says) e.children
        |> List.map (function
          | (Of_thing (_, f) | Of_step (f, _)) when env.thing <> None -> Name f
          | t -> t)
      in
      List.filter_map
        (fun (s : showing) ->
          let field =
            match s.term with
            | Name n when s.levels <> None -> Some n
            | Name n | In (n, _) | Sum (n, _) -> (
                match List.assoc_opt n env.names with
                | Some (Field f)
                | Some (Value (f, _))
                | Some (Unset f)
                | Some (Span (f, _, _)) ->
                    Some f.name
                | Some Absent -> None
                | None ->
                    Option.map
                      (fun (f : field) -> f.name)
                      (field_of env.table n))
            | Of_thing (_, f) -> Some f
            | Literal _ | Of_step _ -> None
          in
          Option.map
            (fun field ->
              {
                property = s.property;
                levels = s.levels;
                field;
                by =
                  (if List.mem s.property out then Left_out
                   else if List.mem s.term said then Labelled
                   else Drawn);
              })
            field)
        e.showings
      @ guides ~noted env out e.children)
    es

let rec every p marks =
  List.concat_map
    (fun m -> (if p m then [ m ] else []) @ every p m.children)
    marks

let of_shape s marks = every (fun m -> m.shape = s) marks

let emphasise sink (d : t) marks =
  List.fold_left
    (fun marks (shape, v, w, line) ->
      let is m =
        m.shape = shape
        &&
        match (v, m.key) with
        | Some v, Some (_, Word k) -> v = k
        | Some _, _ -> false
        | None, _ -> m.weight = Plain
      in
      if every is marks = [] && marks <> [] then
        Reader.problem sink line "There is no %s%s to emphasise."
          (match v with
          | None -> "other " ^ shape_name shape
          | Some _ -> shape_name shape)
          (match v with Some v -> " of " ^ v | None -> "");
      let rec weigh m =
        let m = { m with children = List.map weigh m.children } in
        if is m then { m with weight = w } else m
      in
      List.map weigh marks)
    marks
    (* what is named comes before "other" *)
    (List.filter (fun (_, v, _, _) -> v <> None) d.emphasis
    @ List.filter (fun (_, v, _, _) -> v = None) d.emphasis)

(* ---- From a description to its parts ---- *)

type context = {
  library : Library.t;
  sink : Reader.sink;
  mutable read : t list;
}
(** Problems are gathered over several files; each keeps its own. *)

let in_file ctx file f =
  let s = { Reader.file; problems = [] } in
  let r = f s in
  List.iter
    (fun p ->
      if not (List.mem p ctx.sink.problems) then
        ctx.sink.problems <- ctx.sink.problems @ [ p ])
    s.problems;
  r

let find ctx (from : string) line kind name : t =
  let kind_name =
    match kind with
    | Template -> "template"
    | Visualization -> "visualization"
    | Transformation -> "transformation"
  in
  match Library.find ctx.library name with
  | [ e ] when e.kind = kind -> (
      match List.find_opt (fun (d : t) -> d.name = name) ctx.read with
      | Some d -> d
      | None ->
          let d =
            in_file ctx e.file (fun s -> Reader.read s e.kind e.name e.node)
          in
          ctx.read <- d :: ctx.read;
          d)
  | found ->
      in_file ctx from (fun s ->
          match found with
          | [] ->
              Reader.problem s line
                "No %s is called \"%s\" here or in the files beside this one.%s"
                kind_name name
                (match ctx.library.unread with
                | [] -> ""
                | l ->
                    " These could not be read: "
                    ^ Words.list (List.map (fun (f, m) -> f ^ " (" ^ m ^ ")") l)
                    ^ ".")
          | [ _ ] -> Reader.problem s line "\"%s\" is not a %s." name kind_name
          | l ->
              Reader.problem s line
                "\"%s\" is the name of more than one description, in %s." name
                (Words.list (List.map (fun (e : Library.entry) -> e.file) l)));
      raise Told

(** The subject that is an activity of a system in a file beside this one. *)
let activity ctx (d : t) name system line : table =
  let say fmt =
    Printf.ksprintf
      (fun m ->
        in_file ctx d.file (fun s -> Reader.problem s line "%s" m);
        raise Told)
      fmt
  in
  match
    List.filter
      (fun (s : Library.system) -> s.system = system)
      ctx.library.systems
  with
  | [ s ] -> (
      match
        List.filter
          (fun (n : Source.node) -> n.text = "activity " ^ name)
          s.nodes
      with
      | [ n ] -> in_file ctx s.from (fun sink -> System.read sink s.nodes n)
      | [] -> say "The system \"%s\" has no activity \"%s\"." system name
      | _ -> say "The system \"%s\" has two activities \"%s\"." system name)
  | [] ->
      say "No system is called \"%s\" in the files beside this one.%s" system
        (match
           List.filter
             (fun (f, _) -> Filename.check_suffix f ".system")
             ctx.library.unread
         with
        | [] -> ""
        | l ->
            " These could not be read: "
            ^ Words.list (List.map (fun (f, m) -> f ^ " (" ^ m ^ ")") l)
            ^ ".")
  | l ->
      say "\"%s\" is the name of more than one system, in %s." system
        (Words.list (List.map (fun (s : Library.system) -> s.from) l))

let rec subject ctx seen (d : t) : table =
  let say line fmt =
    Printf.ksprintf
      (fun m -> in_file ctx d.file (fun s -> Reader.problem s line "%s" m))
      fmt
  in
  match (d.made, d.subject) with
  | Some (src, _, line), _ ->
      if List.mem src (d.name :: seen) then begin
        say line "\"%s\" would be made from itself." d.name;
        raise Told
      end;
      subject ctx (d.name :: seen) (find ctx d.file line Visualization src)
  | None, own -> (
      match own with
      | Own [ t ] -> t
      | Own [] -> raise Told
      | Own _ ->
          say d.line "\"%s\" has several tables. This version reads one." d.name;
          raise Told
      | No_subject ->
          say d.line "\"%s\" has no subject." d.name;
          raise Told
      | Activity (a, system, line) -> activity ctx d a system line
      | That_of (name, line) ->
          if List.mem name (d.name :: seen) then begin
            say line "The subject of \"%s\" comes round to itself." d.name;
            raise Told
          end;
          subject ctx (d.name :: seen) (find ctx d.file line Visualization name)
      )

let word_of (t : table) name w =
  match field_of t name with
  | Some f when List.mem w f.words -> Some (f, Word w)
  | _ -> None

(** The field a view state holds values of. *)
let state_field (t : table) (s : state_decl) =
  match s.kind with
  | Yes_or_no ->
      Some
        {
          name = s.state;
          words = [ "yes"; "no" ];
          number = false;
          ordered = false;
        }
  | A_value | Maybe | A_range -> field_of t s.holds

(** What a view state is, from the words that give it. *)
let held_of ?(first = false) sink (t : table) (s : state_decl) (f : field) text
    line =
  let one w =
    if f.number then
      match Words.number w with
      | Some n
        when List.exists (fun r -> get r f.name = Some (Number n)) t.records ->
          Some (Number n)
      | _ -> None
    else if List.mem w f.words then Some (Word w)
    else None
  in
  let fail () =
    let can =
      if f.number then
        let ns =
          List.filter_map
            (fun r ->
              match get r f.name with Some (Number n) -> Some n | _ -> None)
            t.records
        in
        match ns with
        | [] -> "there is no " ^ f.name
        | n :: _ ->
            Printf.sprintf "%s is from %s to %s" f.name
              (show (Number (List.fold_left Float.min n ns)))
              (show (Number (List.fold_left Float.max n ns)))
      else describe f
    in
    Reader.problem sink line "%s cannot be %s%s: %s." s.state text
      (if first then " at first" else "")
      can;
    None
  in
  match s.kind with
  | Maybe when text = "none" -> Some (Unset f)
  | A_value | Yes_or_no | Maybe -> (
      match one text with Some v -> Some (Value (f, v)) | None -> fail ())
  | A_range -> (
      match
        Option.map (fun (a, b) -> (one a, one b)) (Words.cut " to " text)
      with
      | Some (Some (Number x), Some (Number y)) when x <= y ->
          Some (Span (f, x, y))
      | _ -> fail ())

(** The view state at a step, counted from 1: what each step before it and the
    step itself say, carried over. Step 0 is the view state as declared. *)
let at_step ctx (d : t) k : state =
  let step = if d.steps = [] then 0 else k in
  if d.states = [] then { held = []; step }
  else
    let t = subject ctx [] d in
    in_file ctx d.file (fun sink ->
        let fields =
          List.filter_map
            (fun s ->
              match state_field t s with
              | Some f -> Some (s, f)
              | None ->
                  Reader.problem sink s.state_at
                    "The subject has no field \"%s\"." s.holds;
                  None)
            d.states
        in
        let first =
          List.filter_map
            (fun (s, f) ->
              Option.map
                (fun b -> (s.state, b))
                (held_of ~first:true sink t s f s.first s.state_at))
            fields
        in
        let held =
          List.fold_left
            (fun held (st : step) ->
              List.fold_left
                (fun held (k, v, line) ->
                  match List.find_opt (fun (s, _) -> s.state = k) fields with
                  | None -> held
                  | Some (s, f) -> (
                      match held_of sink t s f v line with
                      | Some b ->
                          List.map
                            (fun (n, x) -> if n = k then (n, b) else (n, x))
                            held
                      | None -> held))
                held st.given)
            first
            (List.filteri (fun i _ -> i < step) d.steps)
        in
        { held; step })

(** The view state as it is at first. *)
let at_first ctx (d : t) : state = at_step ctx d 1

(** A step's number, name and the values of its own. *)
let step_env (d : t) k =
  match if k > 0 then List.nth_opt d.steps (k - 1) else None with
  | Some s ->
      let states = List.map (fun (x : state_decl) -> x.state) d.states in
      Some
        ( k,
          s.step,
          List.filter (fun (n, _, _) -> not (List.mem n states)) s.given )
  | _ -> None

let duplicated sink (args : argument list) =
  List.iteri
    (fun i (a : argument) ->
      if
        List.exists
          (fun (b : argument) -> b.name = a.name)
          (List.filteri (fun j _ -> j < i) args)
      then Reader.problem sink a.at "\"%s\" is given twice." a.name)
    args

(** The arguments of a template or of a part, checked against what each
    parameter accepts. *)
let bind ctx ~(from : t) ~line ~(into : t) ~(outer : (string * binding) list)
    (t : table) (args : argument list) =
  in_file ctx from.file (fun sink ->
      duplicated sink args;
      List.iter
        (fun (a : argument) ->
          if not (List.exists (fun (n, _, _) -> n = a.name) into.parameters)
          then
            Reader.problem sink a.at "\"%s\" has no parameter \"%s\"." into.name
              a.name)
        args;
      List.filter_map
        (fun (name, accepts, _) ->
          match List.find_opt (fun (a : argument) -> a.name = name) args with
          | None ->
              Reader.problem sink line "\"%s\" needs \"%s\"." into.name name;
              Some (name, Absent)
          | Some { given; at; _ } -> (
              let fail needs got =
                Reader.problem sink at "%s is %s, and %s." name needs got;
                Some (name, Absent)
              in
              let as_field needs ok =
                match field_of t given with
                | Some f ->
                    if not (ok f) then ignore (fail needs (describe f));
                    (* bound even so, so that what it leads to is said too *)
                    Some (name, Field f)
                | None ->
                    fail needs
                      (Printf.sprintf "the subject has no field \"%s\"" given)
              in
              match accepts with
              | Records ->
                  if given = t.table then None
                  else
                    fail "a list of records"
                      (Printf.sprintf "the subject has only \"%s\"" t.table)
              | Ordered_field ->
                  as_field "a field with an order" (fun f -> f.ordered)
              | Number_field -> as_field "a number" (fun f -> f.number)
              | Any_field -> as_field "a field" (fun _ -> true)
              | Value_of f -> (
                  match (List.assoc_opt given outer, word_of t f given) with
                  | Some (Value (g, v)), _ when g.name = f ->
                      Some (name, Value (g, v))
                  | Some Absent, _ -> Some (name, Absent)
                  | _, Some (g, v) -> Some (name, Value (g, v))
                  | _ ->
                      fail ("a " ^ f) (Printf.sprintf "\"%s\" is not one" given)
                  )))
        into.parameters)

let rec parts ctx seen (d : t) (names : (string * binding) list) (state : state)
    : part list =
  match d.made with
  | Some (src, by, line) -> made ctx seen d src by line
  | None ->
      let t = subject ctx [] d in
      let names = names @ state.held in
      let env names =
        {
          names;
          table = t;
          uses = [];
          fixed = [];
          step = step_env d state.step;
          thing = None;
        }
      in
      let simple () =
        let own_env = env names in
        let own =
          in_file ctx d.file (fun s ->
              List.concat_map
                (marks s own_env ~added:false ~what:"the subject" ~key:None
                   t.records)
                d.elements)
        in
        let from_template, its_guides, its_uses =
          match d.uses with
          | None -> ([], [], [])
          | Some (name, args, line) ->
              let tpl = find ctx d.file line Template name in
              let e =
                env (bind ctx ~from:d ~line ~into:tpl ~outer:names t args)
              in
              let m =
                in_file ctx tpl.file (fun s ->
                    List.concat_map
                      (marks s e ~added:false ~what:"the subject" ~key:None
                         t.records)
                      tpl.elements)
              in
              (m, guides e d.no_guide tpl.elements, e.uses)
        in
        let marks =
          in_file ctx d.file (fun s -> emphasise s d (from_template @ own))
        in
        [
          {
            part = "";
            table = t;
            marks;
            responses = [];
            guides = its_guides @ guides own_env d.no_guide d.elements;
            used = its_uses @ own_env.uses;
          };
        ]
      in
      let say line fmt =
        Printf.ksprintf
          (fun m -> in_file ctx d.file (fun s -> Reader.problem s line "%s" m))
          fmt
      in
      if d.parts = [] then begin
        if d.elements = [] && d.uses = None then
          say d.line "\"%s\" draws nothing." d.name;
        List.iter
          (fun (a : addition) ->
            say a.at "There is no part \"%s\" to add to." a.part)
          d.additions;
        simple ()
      end
      else begin
        if d.elements <> [] || d.uses <> None then
          say d.line
            "This version reads either parts side by side or elements, not \
             both.";
        let part (name, vis, args, line) =
          try
            if List.mem vis (d.name :: seen) then begin
              say line "\"%s\" would contain itself." vis;
              raise Told
            end;
            let v = find ctx d.file line Visualization vis in
            if v.steps <> [] then
              say line
                "\"%s\" has steps. This version cannot draw the steps of a \
                 part, only its first."
                vis;
            let bound =
              bind ctx ~from:d ~line ~into:v ~outer:names (subject ctx [] v)
                args
            in
            match parts ctx (d.name :: seen) v bound (at_first ctx v) with
            | [ p ] -> Some { p with part = name }
            | _ ->
                say line
                  "\"%s\" has parts of its own. This version combines only \
                   single ones."
                  vis;
                None
          with Told -> None
        in
        let made = List.filter_map part d.parts in
        List.iter
          (fun (a : addition) ->
            if not (List.exists (fun (n, _, _, _) -> n = a.part) d.parts) then
              say a.at "There is no part \"%s\" to add to." a.part)
          d.additions;
        List.map
          (fun p ->
            List.fold_left
              (fun p (a : addition) ->
                if a.part <> p.part then p
                else begin
                  let e = { (env names) with table = p.table } in
                  let added =
                    in_file ctx d.file (fun s ->
                        List.concat_map
                          (marks s e ~added:true ~what:"the subject" ~key:None
                             p.table.records)
                          a.elements)
                  in
                  let across =
                    List.find_opt (fun g -> g.property = Across) p.guides
                  in
                  List.iter
                    (fun m ->
                      List.iter
                        (fun (prop, f, _) ->
                          if
                            prop = Across
                            && Option.map (fun g -> g.field) across <> Some f
                          then
                            say a.at
                              "%s shows nothing across for %s, so nothing can \
                               be placed by it."
                              p.part f)
                        m.shows)
                    added;
                  List.iter
                    (fun (r : response) ->
                      if of_shape r.pressed p.marks = [] then
                        say r.at "%s has no %s to press." p.part
                          (shape_name r.pressed);
                      match
                        ( List.assoc_opt r.state state.held,
                          field_of p.table r.takes )
                      with
                      | None, _ ->
                          say r.at "There is no view state \"%s\"." r.state
                      | _, None ->
                          say r.at "A %s has no \"%s\"." (shape_name r.pressed)
                            r.takes
                      | ( Some
                            (Value (f, _) | Unset f | Span (f, _, _) | Field f),
                          Some g ) ->
                          if f.name <> g.name then
                            say r.at "%s is a %s, and this would make it a %s."
                              r.state f.name g.name
                      | Some Absent, _ -> ())
                    a.responses;
                  {
                    p with
                    marks = p.marks @ added;
                    responses = p.responses @ a.responses;
                    guides = p.guides @ guides e [] a.elements;
                    used = p.used @ e.uses;
                  }
                end)
              p d.additions)
          made
      end

(** A visualization made by a transformation: a panel for each step of its
    source, with the source's marks as they are at that step. *)
and made ctx seen (d : t) src by line : part list =
  let say file line fmt =
    Printf.ksprintf
      (fun m -> in_file ctx file (fun s -> Reader.problem s line "%s" m))
      fmt
  in
  if List.mem src (d.name :: seen) then begin
    say d.file line "\"%s\" would be made from itself." d.name;
    raise Told
  end;
  let tr = find ctx d.file line Transformation by in
  let s = find ctx d.file line Visualization src in
  (match tr.takes with
  | Some ("a visualization with steps", _) ->
      if s.steps = [] then begin
        in_file ctx d.file (fun sink ->
            Reader.refuse sink line ~reason:"it has no steps"
              "\"%s\" has no steps, and %s takes a visualization with steps."
              src by);
        raise Told
      end
  | Some (w, at) ->
      say tr.file at
        "\"%s\" cannot be read as what a transformation takes by this version."
        w;
      raise Told
  | None ->
      say tr.file tr.line
        "Say what %s takes, as in \"from: a visualization with steps\"." by;
      raise Told);
  let panel =
    match tr.elements with
    | [ ({ shape = Panel; _ } as p) ] -> p
    | _ ->
        say tr.file tr.line
          "This version reads a transformation that makes a panel for each \
           step, and nothing besides.";
        raise Told
  in
  let t = subject ctx [] s in
  List.mapi
    (fun i (st : step) ->
      let k = i + 1 in
      let inner =
        match parts ctx (d.name :: seen) s [] (at_step ctx s k) with
        | [ p ] -> p
        | _ ->
            say d.file line
              "\"%s\" has parts. This version makes panels of a single one." src;
            raise Told
      in
      let env =
        {
          names = [];
          table = t;
          uses = [];
          fixed = [];
          thing = None;
          step =
            Some
              ( k,
                st.step,
                match step_env s k with Some (_, _, own) -> own | None -> [] );
        }
      in
      let drawn =
        in_file ctx tr.file (fun sink ->
            List.concat_map
              (fun (e : element) ->
                if e.shape = Source_elements then inner.marks
                else
                  marks sink env ~added:false ~what:"the panel" ~key:None
                    t.records e)
              panel.children)
      in
      {
        part = Printf.sprintf "panel %d" k;
        table = t;
        marks = drawn;
        guides = inner.guides;
        responses = [];
        used = inner.used @ env.uses;
      })
    s.steps

(** What a made visualization keeps of its source: its message and intent. *)
let effective ctx (d : t) =
  match d.made with
  | None -> d
  | Some (src, by, line) -> (
      try
        let tr = find ctx d.file line Transformation by in
        let s = find ctx d.file line Visualization src in
        let kept k = List.exists (fun (x, _) -> x = k) tr.kept in
        {
          d with
          message =
            (if d.message = None && kept "message" then s.message else d.message);
          intent =
            (if d.intent = None && kept "intent" then s.intent else d.intent);
        }
      with Told -> d)

(** The view state after a mark whose record has [w] is pressed. Every such mark
    must lead to the same state. *)
let press (ps : part list) shape w (state : state) : (state, string) result =
  let outcomes =
    List.concat_map
      (fun p ->
        let here =
          List.filter (fun (r : response) -> r.pressed = shape) p.responses
        in
        of_shape shape p.marks
        |> List.filter (fun m ->
            List.exists (fun (_, v) -> v = Word w) m.record)
        |> List.map (fun m ->
            List.fold_left
              (fun st (r : response) ->
                match (get m.record r.takes, field_of p.table r.takes) with
                | Some v, Some f ->
                    {
                      st with
                      held =
                        List.map
                          (fun (n, b) ->
                            if n = r.state then (n, Value (f, v)) else (n, b))
                          st.held;
                    }
                | _ -> st)
              state here))
      ps
  in
  match List.sort_uniq compare outcomes with
  | [ s ] -> Ok s
  | [] ->
      Error
        (Printf.sprintf "There is no %s in %s to press." (shape_name shape) w)
  | _ ->
      Error
        (Printf.sprintf
           "Pressing one %s in %s and pressing another lead to different \
            views. Say which."
           (shape_name shape) w)

(** [a point in Q3 is pressed] *)
let event s =
  match Option.bind (Words.drop "a " s) (Words.drop_end " is pressed") with
  | Some rest -> (
      match Words.cut " in " rest with
      | Some (shape, w) -> Option.map (fun x -> (x, w)) (shape_named shape)
      | None -> None)
  | None -> None
