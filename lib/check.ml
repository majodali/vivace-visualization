(** What can be said of a description without drawing it. *)

open Model
open Scene

type report = {
  name : string;
  what : string;
  problems : problem list;
  remarks : string list;
  chosen : string list;
  held : int;  (** expectations and refusals that came out as written *)
}

(** [Fitting parts is half of the minutes]: exactly that share of the whole. *)
let share (t : table) m : (unit, string) result option =
  let shares =
    [
      ("half", 1., 2.);
      ("a third", 1., 3.);
      ("two thirds", 2., 3.);
      ("a quarter", 1., 4.);
      ("three quarters", 3., 4.);
      ("a fifth", 1., 5.);
      ("a tenth", 1., 10.);
    ]
  in
  let read =
    match Words.cut " is " m with
    | None -> None
    | Some (a, rest) ->
        Option.bind (Words.cut " of the " rest) (fun (s, f) ->
            match
              ( List.find_opt (fun (x, _, _) -> x = s) shares,
                List.find_opt
                  (fun (g : field) -> g.name = f && g.number)
                  t.fields )
            with
            | Some s, Some f -> Some (a, s, f)
            | _ -> None)
  in
  Option.map
    (fun (a, (words, part, whole), (f : field)) ->
      let sum records =
        List.fold_left
          (fun n r ->
            match get r f.name with Some (Number x) -> n +. x | _ -> n)
          0. records
      in
      match List.filter (fun (g : field) -> List.mem a g.words) t.fields with
      | [ g ] ->
          let some =
            sum (List.filter (fun r -> get r g.name = Some (Word a)) t.records)
          and all = sum t.records in
          if
            all > 0.
            && Float.abs ((some *. whole) -. (all *. part)) <= 1e-9 *. all
          then Ok ()
          else
            Error
              (Printf.sprintf "%s is %s of %s %s, which is not %s" a
                 (show (Number some)) (show (Number all)) f.name words)
      | [] -> Error (Printf.sprintf "there is no \"%s\" in the subject" a)
      | l ->
          Error
            (Printf.sprintf "\"%s\" could be any of these: %s" a
               (Words.list (List.map (fun (g : field) -> g.name) l))))
    read

(** [in Q3, cargo passes city]: above it there, and not before; or
    [Fitting parts is half of the minutes]. [None] when the message is not of a
    form this version can check. *)
let message (t : table) m : (unit, string) result option =
  match share t m with
  | Some r -> Some r
  | None -> (
      match Option.bind (Words.drop "in " m) (Words.cut ", ") with
      | None -> None
      | Some (w, rest) -> (
          let holding x =
            List.filter (fun (f : field) -> List.mem x f.words) t.fields
          in
          match
            ( Words.cut " passes " rest,
              holding w,
              List.filter (fun (f : field) -> f.number) t.fields )
          with
          | Some (a, b), [ time ], [ measure ] when time.ordered -> (
              match (holding a, holding b) with
              | [ f ], [ g ] when f.name = g.name ->
                  let at w x =
                    List.find_map
                      (fun r ->
                        if
                          get r time.name = Some (Word w)
                          && get r f.name = Some (Word x)
                        then
                          match get r measure.name with
                          | Some (Number n) -> Some n
                          | _ -> None
                        else None)
                      t.records
                  in
                  let rec before = function
                    | x :: y :: _ when y = w -> Some x
                    | _ :: r -> before r
                    | [] -> None
                  in
                  Some
                    (match (at w a, at w b, before time.words) with
                    | Some x, Some y, _ when x <= y ->
                        Error
                          (Printf.sprintf "in %s %s is %s and %s is %s" w a
                             (show (Number x)) b (show (Number y)))
                    | Some _, Some _, None ->
                        Error
                          (Printf.sprintf
                             "%s is the first %s, so nothing is passed in it" w
                             time.name)
                    | Some _, Some _, Some p -> (
                        match (at p a, at p b) with
                        | Some x, Some y when x <= y -> Ok ()
                        | Some _, Some _ ->
                            Error
                              (Printf.sprintf "%s was above %s already in %s" a
                                 b p)
                        | _ ->
                            Error
                              (Printf.sprintf "%s is not given for both in %s"
                                 measure.name p))
                    | _ ->
                        Error
                          (Printf.sprintf "%s is not given for both in %s"
                             measure.name w))
              | _ -> None)
          | _ -> None))

let plural n one = Printf.sprintf "%d %s%s" n one (if n = 1 then "" else "s")

let push (ctx : context) p =
  if not (List.mem p ctx.sink.problems) then
    ctx.sink.problems <- ctx.sink.problems @ [ p ]

let say ctx file line fmt =
  Printf.ksprintf (fun text -> push ctx { file; line; text; reason = text }) fmt

(** Every way to fill the parameters that take one value. *)
let fillings ctx (d : t) : (string * binding) list list =
  List.fold_left
    (fun all (name, accepts, line) ->
      match accepts with
      | Value_of f -> (
          match field_of (subject ctx [] d) f with
          | Some field when field.words <> [] ->
              List.concat_map
                (fun names ->
                  List.map
                    (fun w -> names @ [ (name, Value (field, Word w)) ])
                    field.words)
                all
          | _ ->
              say ctx d.file line "The subject has no field of words \"%s\"." f;
              all)
      | _ ->
          say ctx d.file line
            "A visualization takes single values, such as \"a quarter\". \
             Records and fields are for a template.";
          all)
    [ [] ] d.parameters

(** Every view that can be reached by pressing, from the first. *)
let views ctx (d : t) : part list list =
  let rec go seen out = function
    | [] -> List.rev out
    | (_, st) :: rest when List.mem st seen -> go seen out rest
    | (names, st) :: rest ->
        let ps = parts ctx [] d names st in
        let next =
          if st.held = [] then []
          else
            List.concat_map
              (fun (p : part) ->
                List.concat_map
                  (fun (r : response) ->
                    of_shape r.pressed p.marks
                    |> List.filter_map (fun m ->
                        match
                          (get m.record r.takes, field_of p.table r.takes)
                        with
                        | Some v, Some f ->
                            Some
                              ( names,
                                {
                                  st with
                                  held =
                                    List.map
                                      (fun (n, b) ->
                                        if n = r.state then (n, Value (f, v))
                                        else (n, b))
                                      st.held;
                                } )
                        | _ -> None))
                  p.responses)
              ps
        in
        go (st :: seen) (ps :: out) (rest @ next)
  in
  let starts =
    if d.steps = [] then [ at_first ctx d ]
    else List.mapi (fun i _ -> at_step ctx d (i + 1)) d.steps
  in
  List.concat_map
    (fun names -> go [] [] (List.map (fun st -> (names, st)) starts))
    (fillings ctx d)

(** The body of a description and its message: all that a refusal may turn on.
*)
let sound ctx (d : t) =
  let vs = try views ctx d with Told -> [] in
  let remark =
    match d.message with
    | None -> []
    | Some (m, line) -> (
        match try Some (subject ctx [] d) with Told -> None with
        | None -> []
        | Some t -> (
            match message t m with
            | Some (Ok ()) -> []
            | Some (Error reason) ->
                push ctx
                  {
                    file = d.file;
                    line;
                    reason;
                    text =
                      Printf.sprintf "The message does not hold: %s." reason;
                  };
                []
            | None ->
                [
                  Printf.sprintf
                    "The message \"%s\" is not checked. This version checks \
                     \"in WHEN, A passes B\" and \"A is half of the F\"."
                    m;
                ]))
  in
  (vs, remark)

let fresh (ctx : context) =
  { ctx with sink = { Reader.file = ctx.sink.file; problems = [] } }

let refusals ctx (d : t) =
  let found d =
    let c = fresh ctx in
    ignore (sound c d);
    c.sink.problems
  in
  let usual =
    if d.refused = [] || d.kind = Transformation then []
    else List.map (fun p -> p.reason) (found d)
  in
  List.filter_map
    (fun (k, v, why, line) ->
      let changed =
        match (k, d.uses) with
        | "from", _ when d.kind = Transformation ->
            Some
              {
                (Reader.blank Visualization ("made from " ^ v) d.file line) with
                made = Some (v, d.name, line);
              }
        | "message", _ -> Some { d with message = Some (v, line) }
        | _, Some (t, args, l)
          when List.exists (fun (a : argument) -> a.name = k) args ->
            Some
              {
                d with
                uses =
                  Some
                    ( t,
                      List.map
                        (fun (a : argument) ->
                          if a.name = k then { a with given = v } else a)
                        args,
                      l );
              }
        | _ ->
            say ctx d.file line
              "\"%s\" is nothing that \"%s\" gives, so it cannot be refused." k
              d.name;
            None
      in
      Option.bind changed (fun d' ->
          let reasons =
            List.filter
              (fun r -> not (List.mem r usual))
              (List.map (fun p -> p.reason) (found d'))
          in
          let bare r = Option.value ~default:r (Words.drop_end "." r) in
          if reasons = [] then begin
            say ctx d.file line
              "\"%s: %s\" was to be refused, and nothing is wrong with it." k v;
            None
          end
          else if List.exists (fun r -> bare r = bare why) reasons then Some []
          else
            Some
              [
                Printf.sprintf
                  "\"%s: %s\" is refused, and for another reason than the one \
                   given: %s. [line %d]"
                  k v
                  (bare (List.hd reasons))
                  line;
              ]))
    d.refused

(** Expectations, taken in order: each press follows from the view before. *)
let expectations ctx (d : t) =
  let held = ref 0 in
  let hold = function
    | line, Error m -> say ctx d.file line "%s" m
    | _, Ok () -> incr held
  in
  let view st = parts ctx [] d [] st in
  let rec one (st : state) before ps (n : Source.node) =
    match beyond st ps n with Some r -> r | None -> one_of_before before ps n
  (* Forms for steps, panels and cells. *)
  and beyond (st : state) ps (n : Source.node) =
    let t = n.text in
    let count what got wanted =
      if string_of_int got = wanted then Ok ()
      else
        Error
          (Printf.sprintf "%s: expected %s, and there are %d." what wanted got)
    in
    let said m = String.concat " " (List.map (fun c -> c.text) m.children) in
    let has_level m level prop =
      List.exists
        (fun (p, _, v) ->
          (prop = "" || property_name p = prop) && v = Word level)
        m.shows
    in
    let level_and_property s =
      match List.rev (String.split_on_char ' ' s) with
      | p :: rest
        when List.exists
               (fun x -> property_name x = p)
               [ Strength; Outline; Fill ] ->
          Some (String.concat " " (List.rev rest), p)
      | _ -> None
    in
    let all s = List.concat_map (fun (p : part) -> of_shape s p.marks) ps in
    let in_state name m =
      match List.assoc_opt name st.held with
      | Some (Span (f, lo, hi)) -> (
          match get m.record f.name with
          | Some (Number x) -> lo <= x && x <= hi
          | _ -> false)
      | Some (Value (f, v)) -> get m.record f.name = Some v
      | _ -> false
    in
    let unquote s = Option.value ~default:s (Words.quoted s) in
    match
      ( Option.bind (Words.drop "at " t) (Words.cut ", "),
        Option.bind (Words.drop "in panel " t) (Words.cut ", "),
        Words.key t )
    with
    | Some (s, rest), _, _
      when List.exists (fun (x : step) -> x.step = s) d.steps ->
        let rec index i = function
          | (x : step) :: _ when x.step = s -> i
          | _ :: r -> index (i + 1) r
          | [] -> i
        in
        let k = index 1 d.steps in
        let st' = at_step ctx d k in
        Some (one st' None (view st') { n with text = rest })
    | _, Some (i, rest), _ -> (
        match List.filter (fun (p : part) -> p.part = "panel " ^ i) ps with
        | [] -> Some (Error (Printf.sprintf "There is no panel %s." i))
        | here -> Some (one st None here { n with text = rest }))
    | _, _, Some ("steps", v) -> Some (count "steps" (List.length d.steps) v)
    | _, _, Some ("panels", v) ->
        Some
          (count "panels"
             (List.length
                (List.filter
                   (fun (p : part) -> Words.drop "panel " p.part <> None)
                   ps))
             v)
    | _, _, Some (k, l) when Words.drop_end " say" k <> None -> (
        let k = Option.get (Words.drop_end " say" k) in
        match Words.cut " " k with
        | Some (plural, which) when shapes_named plural <> None ->
            let s = Option.get (shapes_named plural) in
            let pick =
              match Option.bind (Words.drop "at " which) level_and_property with
              | Some (level, prop) -> fun m -> has_level m level prop
              | None -> in_state which
            in
            if
              Words.drop "at " which = None
              && not (List.mem_assoc which st.held)
            then
              Some
                (Error (Printf.sprintf "There is no view state \"%s\"." which))
            else
              let got =
                List.filter pick (all s) |> List.map said |> Words.list
              in
              Some
                (if got = l then Ok ()
                 else
                   Error
                     (Printf.sprintf "%s: expected %s, and there is %s." k l
                        (if got = "" then "none" else got)))
        | _ -> None)
    | _ -> (
        match
          ( Option.bind (Words.drop "every " t) (Words.cut " is "),
            Option.bind (Words.drop "the " t) (Words.cut " says ") )
        with
        | Some (shape, lp), _
          when shape_named shape <> None && level_and_property lp <> None ->
            let s = Option.get (shape_named shape) in
            let level, prop = Option.get (level_and_property lp) in
            let off =
              List.filter (fun m -> not (has_level m level prop)) (all s)
            in
            Some
              (if off = [] && all s <> [] then Ok ()
               else
                 Error
                   (Printf.sprintf "%s: expected every %s %s, and %s not: %s." t
                      shape lp
                      (if List.length off = 1 then "this is" else "these are")
                      (Words.list (List.map said off))))
        | _, Some (ls, x) -> (
            match Words.cut " " ls with
            | Some (level, shape) when shape_named shape <> None ->
                let s = Option.get (shape_named shape) in
                Some
                  (match
                     List.filter (fun m -> has_level m level "") (all s)
                   with
                  | [ m ] ->
                      if said m = unquote x then Ok ()
                      else
                        Error
                          (Printf.sprintf "%s: expected %s, and it says %s." t
                             (unquote x) (said m))
                  | l ->
                      Error
                        (Printf.sprintf "%s: there are %d %s %ss." t
                           (List.length l) level shape))
            | _ -> None)
        | _ -> None)
  and one_of_before before ps (n : Source.node) =
    let part name k =
      match List.find_opt (fun (p : part) -> p.part = name) ps with
      | Some p -> k p
      | None -> Error (Printf.sprintf "There is no part \"%s\"." name)
    in
    let same what got wanted =
      if got = wanted then Ok ()
      else
        Error
          (Printf.sprintf "%s: expected %s, and there is %s." what wanted got)
    in
    let t = n.text in
    match
      (Words.cut "'s title says " t, Words.cut "'s bars, top to bottom, say: " t)
    with
    | Some (p, q), _ when Words.quoted q <> None ->
        part p (fun p ->
            same (p.part ^ "'s title")
              (match List.filter (fun m -> m.title) p.marks with
              | [ m ] -> "\"" ^ m.text ^ "\""
              | l -> Printf.sprintf "%d titles" (List.length l))
              q)
    | _, Some (p, l) ->
        part p (fun p ->
            same (p.part ^ "'s bars")
              (of_shape Bar p.marks
              |> List.map (fun m ->
                  String.concat " " (List.map (fun c -> c.text) m.children))
              |> Words.list)
              l)
    | _ -> (
        match
          (Words.cut " is unchanged but for the " t, Words.key t, before)
        with
        | Some (p, s), _, Some before when shape_named s <> None ->
            let without ps =
              List.find_opt (fun x -> x.part = p) ps
              |> Option.map (fun x ->
                  List.filter (fun m -> Some m.shape <> shape_named s) x.marks)
            in
            part p (fun _ ->
                if without before = without ps then Ok ()
                else
                  Error
                    (Printf.sprintf "%s has changed in more than the %s." p s))
        | _, Some (k, v), _
          when shapes_named k <> None && int_of_string_opt v <> None ->
            let s = Option.get (shapes_named k) in
            same k
              (string_of_int
                 (List.length
                    (List.concat_map (fun p -> of_shape s p.marks) ps)))
              v
        | _, Some ("frames", v), _
          when Option.bind (Words.cut ", around " v) (fun (_, a) ->
                   Words.drop_end
                     (if a = "1 arrow" then " arrow" else " arrows")
                     a)
               <> None ->
            let frames = List.concat_map (fun p -> of_shape Frame p.marks) ps in
            let number f m =
              match get m.record f with
              | Some (Number n) -> int_of_float n
              | _ -> 0
            in
            let around =
              List.fold_left
                (fun n m -> n + number "@last" m - number "@first" m + 1)
                0 frames
            in
            same "frames"
              (Printf.sprintf "%d, around %s" (List.length frames)
                 (plural around "arrow"))
              v
        | _ when t = "the message holds" -> (
            match d.message with
            | None -> Error "There is no message to hold."
            | Some (m, _) -> (
                match message (subject ctx [] d) m with
                | Some (Ok ()) -> Ok ()
                | Some (Error r) ->
                    Error (Printf.sprintf "The message does not hold: %s." r)
                | None ->
                    Error "The message is not of a form this version can check."
                ))
        | _ ->
            Error
              (Printf.sprintf
                 "\"%s\" cannot be read as something to expect by this version."
                 t))
  in
  let check (st : state) before ps (n : Source.node) =
    hold (n.line, one st before ps n)
  in
  (try
     ignore
       (List.fold_left
          (fun st (n : Source.node) ->
            match Words.key n.text with
            | Some ("at first", "") ->
                List.iter (check st None (view st)) n.children;
                st
            | Some (k, "") when Words.drop "when " k <> None -> (
                match Option.bind (Words.drop "when " k) event with
                | None ->
                    hold
                      ( n.line,
                        Error
                          (Printf.sprintf
                             "\"%s\" is not a press this version can read." k)
                      );
                    st
                | Some (shape, w) -> (
                    match press (view st) shape w st with
                    | Error m ->
                        hold (n.line, Error m);
                        st
                    | Ok st' ->
                        List.iter
                          (check st' (Some (view st)) (view st'))
                          n.children;
                        st'))
            | _ ->
                check st None (view st) n;
                st)
          (at_first ctx d) d.expect)
   with Told -> ());
  !held

let distinct l =
  List.fold_left (fun a x -> if List.mem x a then a else a @ [ x ]) [] l

(** What is left unsaid by the drawing: fields of the subject that nothing
    shows, and marks or colours that nothing explains. *)
let unsaid (ps : part list) =
  let tables = distinct (List.map (fun (p : part) -> p.table) ps) in
  List.concat_map
    (fun (t : table) ->
      let here = List.filter (fun (p : part) -> p.table = t) ps in
      let used = List.concat_map (fun p -> p.used) here in
      List.filter_map
        (fun (f : field) ->
          if List.mem f.name used then None
          else
            Some
              (Printf.sprintf "Nothing shows %s, a field of the subject \"%s\"."
                 f.name t.table))
        t.fields
      @ List.concat_map
          (fun (p : part) ->
            let of_part = if p.part = "" then "" else p.part ^ ": " in
            List.filter_map
              (fun m ->
                match m.key with
                | Some (f, v)
                  when ((m.shape = Line && m.ends = None)
                       || m.shape = Bar || m.shape = Note)
                       && (not (List.exists (fun (_, g, _) -> g = f) m.shows))
                       && not
                            (List.exists
                               (fun c -> Words.cut (show v) c.text <> None)
                               m.children) ->
                    Some
                      (Printf.sprintf "%sNothing says which %s a %s is for."
                         of_part f (shape_name m.shape))
                | _ -> None)
              p.marks
            @ List.filter_map
                (fun g ->
                  if
                    g.by = Left_out && g.property = Colour
                    && not
                         (List.exists
                            (fun m ->
                              match m.key with
                              | Some (f, v) when f = g.field ->
                                  List.exists
                                    (fun c -> Words.cut (show v) c.text <> None)
                                    m.children
                              | _ -> false)
                            p.marks)
                  then
                    Some
                      (Printf.sprintf
                         "%sColour shows %s, and nothing says which colour is \
                          which."
                         of_part g.field)
                  else None)
                p.guides)
          here)
    tables
  |> distinct

(** What the renderer settles that the description leaves open. *)
let chosen (d : t) (ps : part list) =
  let guide (p : part) g =
    let high property =
      show (Number (snd (Svg.scale (Svg.largest p property))))
    in
    match (g.property, g.by) with
    | Across, Drawn ->
        Some (Printf.sprintf "an axis along the bottom, for %s" g.field)
    | Up, Drawn ->
        Some
          (Printf.sprintf "an axis up the side, for %s, from 0 to %s" g.field
             (high Up))
    | Length, Drawn ->
        Some
          (Printf.sprintf "a scale beneath the bars, for %s, from 0 to %s"
             g.field (high Length))
    | Colour, Drawn ->
        Some (Printf.sprintf "a key to the colours, for %s" g.field)
    | Colour, Labelled ->
        Some (Printf.sprintf "no key to the colours: the labels say %s" g.field)
    | (Across | Up | Length), Labelled ->
        Some
          (Printf.sprintf "no scale for %s: the labels say %s"
             (property_name g.property) g.field)
    | Shape, Drawn ->
        Some (Printf.sprintf "a key to the shapes, for %s" g.field)
    | Thickness, Drawn ->
        Some (Printf.sprintf "a key to the thickness, for %s" g.field)
    | Down, Drawn ->
        Some
          (Printf.sprintf "a line beneath, saying that down is the %s" g.field)
    | (Shape | Thickness | Down), Labelled ->
        Some
          (Printf.sprintf "no key for %s: the labels say %s"
             (property_name g.property) g.field)
    | (Strength | Outline | Fill), _ | _, Left_out -> None
  in
  let keyed =
    List.concat_map
      (fun (p : part) ->
        List.filter
          (fun g -> g.levels <> None && g.by = Drawn && g.property <> Shape)
          p.guides)
      ps
  in
  let key =
    match distinct (List.map (fun g -> g.field) keyed) with
    | [] -> []
    | fields ->
        [
          "a key beneath, for " ^ Words.list fields;
          Words.list
            (distinct
               (List.filter_map
                  (fun g ->
                    match g.property with
                    | Strength -> Some "faint is a paler cell"
                    | Outline -> Some "heavy is a thicker outline"
                    | Fill -> Some "filled is a coloured cell"
                    | _ -> None)
                  keyed));
        ]
  in
  let panels =
    List.filter (fun (p : part) -> Words.drop "panel " p.part <> None) ps
  in
  let layout =
    (if panels = [] then []
     else
       [
         Printf.sprintf "panels in rows of %d, each the same size"
           (min 3 (List.length panels));
       ])
    @
    match d.controls with
    | Some (cs, _) when d.steps <> [] ->
        [ "a button beneath for each of: " ^ Words.list cs ]
    | _ -> []
  in
  let colours =
    List.concat_map
      (fun (p : part) ->
        List.filter_map
          (fun g ->
            if g.property <> Colour then None
            else
              Option.map
                (fun (f : field) ->
                  "colours: "
                  ^ Words.list
                      (List.map
                         (fun w ->
                           w ^ " "
                           ^
                           match Svg.colour p.table f.name (Word w) with
                           | Some (c, _) -> c
                           | None -> "none")
                         f.words))
                (field_of p.table g.field))
          p.guides)
      ps
  in
  distinct
    (List.concat_map
       (fun (p : part) ->
         List.filter_map
           (fun g ->
             Option.map
               (fun s ->
                 if p.part = "" || Words.drop "panel " p.part <> None then s
                 else p.part ^ ": " ^ s)
               (guide p g))
           p.guides)
       ps
    @ key @ layout @ colours
    @
    if d.emphasis = [] || List.exists Ring.is_ring ps then []
    else [ "strong is a thicker line and a bold label, quiet a thinner line" ])

let shared ctx (d : t) ps =
  List.iter
    (fun (f, names, line) ->
      List.iter
        (fun name ->
          match List.find_opt (fun p -> p.part = name) ps with
          | None ->
              if not (List.exists (fun (n, _, _, _) -> n = name) d.parts) then
                say ctx d.file line "There is no part \"%s\"." name
          | Some p ->
              if
                not
                  (List.exists
                     (fun g -> g.property = Colour && g.field = f)
                     p.guides)
              then say ctx d.file line "In %s, colour does not show %s." name f)
        names;
      let tables =
        List.filter (fun p -> List.mem p.part names) ps
        |> List.map (fun (p : part) -> p.table)
        |> distinct
      in
      if List.length tables > 1 then
        say ctx d.file line
          "%s have different subjects. This version shares a colour within one \
           subject."
          (Words.list names))
    d.shared

let colours ctx (d : t) ps =
  List.iter
    (fun (p : part) ->
      List.iter
        (fun g ->
          match (g.property, field_of p.table g.field) with
          | Colour, Some f when List.length f.words > List.length Svg.palette ->
              say ctx d.file d.line
                "Colour shows %s, which is one of %d words. This version has \
                 %d colours that can be told apart."
                f.name (List.length f.words) (List.length Svg.palette)
          | _ -> ())
        p.guides)
    ps

(** A template alone has no subject: its names are checked, and the rest where
    it is used. *)
let template ctx (d : t) =
  let known = List.map (fun (n, _, _) -> n) d.parameters in
  let name line n =
    if not (List.mem n known) then
      say ctx d.file line
        "There is no \"%s\" here. The template's parameters are: %s." n
        (Words.list known)
  in
  let term line = function
    | Literal _ | Of_step _ | Of_thing _ -> ()
    | Name n | Sum (n, None) -> name line n
    | In (a, b) | Sum (a, Some b) ->
        name line a;
        name line b
  in
  let rec go (e : element) =
    (match e.each with
    | Some (Each n) -> name e.line n
    | Some (Each_unit (u, n)) ->
        name e.line (u ^ "s");
        name e.line n
    | _ -> ());
    Option.iter (fun (t, _) -> term e.line t) e.order;
    List.iter (fun (s : showing) -> term s.at s.term) e.showings;
    List.iter (term e.line) e.says;
    List.iter go e.children
  in
  List.iter go d.elements;
  List.iter
    (fun (s, line) ->
      List.iter
        (fun n -> if Tasks.among known n = None then name line n)
        (match Tasks.read s with Some t -> Tasks.names t | None -> []))
    d.tasks

(** Steps, and how the viewer goes from one to the next. *)
let stepping ctx (d : t) =
  let say line fmt = say ctx d.file line fmt in
  List.iteri
    (fun i (s : step) ->
      if
        List.exists
          (fun (x : step) -> x.step = s.step)
          (List.filteri (fun j _ -> j < i) d.steps)
      then say s.step_at "Two steps are called \"%s\"." s.step)
    d.steps;
  let forward = [ "go to the next step"; "play all" ] in
  let known = forward @ [ "go back"; "go to the first step" ] in
  match (d.controls, d.steps) with
  | None, _ :: _ :: _ ->
      say d.line
        "\"%s\" has %d steps, and nothing lets the viewer go from one to the \
         next. Say what the viewer can do, as in \"viewer can: go to the next \
         step\"."
        d.name (List.length d.steps)
  | None, _ -> ()
  | Some (cs, line), steps ->
      List.iter
        (fun c ->
          if not (List.mem c known) then
            say line
              "\"%s\" cannot be read as something the viewer can do by this \
               version."
              c)
        cs;
      if steps = [] then say line "There are no steps to go between."
      else if
        List.length steps > 1
        && not (List.exists (fun c -> List.mem c forward) cs)
      then
        say line
          "Only the first step can be seen: nothing the viewer can do goes \
           forward."

(** What a transformation takes and gives, and that it says what becomes of each
    aspect of what it takes. *)
let aspects =
  [
    "subject";
    "intent";
    "message";
    "what each property shows";
    "view state";
    "steps";
    "what the viewer can do";
  ]

let transformation ctx (d : t) =
  let say line fmt = say ctx d.file line fmt in
  (match d.takes with
  | Some ("a visualization with steps", _) -> ()
  | Some (w, at) ->
      say at "\"%s\" cannot be read as what is taken by this version." w
  | None -> say d.line "Say what %s takes, as in \"from: ...\"." d.name);
  (match d.gives with
  | Some ("a visualization with no view state", _) -> ()
  | Some (w, at) ->
      say at "\"%s\" cannot be read as what is given by this version." w
  | None -> say d.line "Say what %s gives, as in \"to: ...\"." d.name);
  let rec made_into (e : element) =
    (match e.each with Some Each_step -> [ ("steps", e.line) ] | _ -> [])
    @ (if e.shape = Source_elements && e.arranged <> [] then
         [ ("view state", e.line) ]
       else [])
    @ List.concat_map made_into e.children
  in
  let accounts =
    List.map (fun (k, l) -> (k, l, "kept")) d.kept
    @ List.map (fun (k, _, l) -> (k, l, "left out")) d.left_out
    @ List.map
        (fun (k, l) -> (k, l, "made into panels"))
        (List.concat_map made_into d.elements)
  in
  List.iter
    (fun (k, l, how) ->
      if not (List.mem k aspects) then
        say l "\"%s\" is nothing a visualization has. It has: %s." k
          (Words.list aspects)
      else
        match List.filter (fun (x, _, h) -> x = k && h <> how) accounts with
        | (_, _, other) :: _ when how < other ->
            say l "%s is both %s and %s." k how other
        | _ -> ())
    accounts;
  (match
     List.filter
       (fun a -> not (List.exists (fun (k, _, _) -> k = a) accounts))
       aspects
   with
  | [] -> ()
  | missing ->
      say d.line "%s does not say what becomes of this, in what it takes: %s."
        d.name (Words.list missing));
  if
    d.gives
    = Some ("a visualization with no view state", snd (Option.get d.gives))
  then
    List.iter
      (fun (k, l) ->
        if List.mem k [ "view state"; "steps"; "what the viewer can do" ] then
          say l
            "%s keeps %s, and is to give a visualization with no view state."
            d.name k)
      d.kept;
  List.iter
    (fun (m, l) ->
      if m <> "each panel has the same size and layout" then
        say l "\"%s\" cannot be read as a rule by this version." m)
    d.must

type skeleton = S of shape * place option * bool * skeleton list

let rec skeleton (m : mark) =
  S (m.shape, m.place, m.title, List.map skeleton m.children)

(** The rules a visualization, or the transformation that made it, gives. *)
let musts ctx (d : t) (ps : part list) =
  let rules, by =
    match d.made with
    | Some (_, by, line) -> (
        match find ctx d.file line Transformation by with
        | tr -> (tr.must, Some tr)
        | exception Told -> ([], None))
    (* Its own rules, of a diagram, are read in [arranged]. *)
    | None -> ([], None)
  in
  List.iter
    (fun (m, l) ->
      let file = match by with Some tr -> tr.file | None -> d.file in
      if m = "each panel has the same size and layout" then
        match List.map (fun (p : part) -> List.map skeleton p.marks) ps with
        | first :: rest ->
            List.iteri
              (fun i s ->
                if s <> first then
                  say ctx d.file d.line
                    "Panel %d is laid out unlike panel 1, and each panel is to \
                     have the same layout. [rule at %s, line %d]"
                    (i + 2) file l)
              rest
        | [] -> ())
    rules

(** What each part draws, as the elements that say it, each with its file. *)
let rec drawn_by ctx (d : t) : (string * element) list list =
  match d.made with
  | Some (src, by, line) ->
      let tr = find ctx d.file line Transformation by in
      let source = drawn_by ctx (find ctx d.file line Visualization src) in
      let around =
        List.concat_map (fun (p : element) -> p.children) tr.elements
        |> List.filter (fun (e : element) -> e.shape <> Source_elements)
        |> List.map (fun e -> (tr.file, e))
      in
      List.map (fun part -> around @ part) source
  | None when d.parts <> [] ->
      List.map
        (fun (name, vis, _, line) ->
          let added =
            List.filter (fun (a : addition) -> a.part = name) d.additions
            |> List.concat_map (fun (a : addition) -> a.elements)
            |> List.map (fun e -> (d.file, e))
          in
          List.concat (drawn_by ctx (find ctx d.file line Visualization vis))
          @ added)
        d.parts
  | None ->
      let from_template =
        match d.uses with
        | None -> []
        | Some (name, _, line) ->
            let tpl = find ctx d.file line Template name in
            List.map (fun e -> (tpl.file, e)) tpl.elements
      in
      [ from_template @ List.map (fun e -> (d.file, e)) d.elements ]

(** What the renderer would leave out is said, and not passed over. *)
let drawable ctx (d : t) =
  try
    let parts = drawn_by ctx d in
    let cells =
      List.exists (List.exists (fun (_, (e : element)) -> e.shape = Cell)) parts
    in
    let cannot file line what =
      say ctx file line "This version cannot draw %s." what
    in
    let ring = List.exists (fun (_, (e : element)) -> e.shape = Ring) in
    if List.length parts > 1 && List.exists ring parts then
      cannot d.file d.line "a ring beside another visualization";
    List.iter
      (fun part ->
        List.iter
          (fun (file, line, what) -> cannot file line what)
          (Svg.undrawn ~cells part))
      parts;
    if not cells then begin
      (match (d.steps, d.controls) with
      | _ :: _, Some (_, line) ->
          cannot d.file line "buttons, except beneath a row of cells"
      | _ -> ());
      match d.made with
      | Some (_, _, line) ->
          cannot d.file line "panels, except of a row of cells"
      | None -> ()
    end;
    List.iter
      (fun (shape, _, _, line) ->
        if not (List.mem shape [ Line; Tick; Note ]) then
          cannot d.file line
            (Printf.sprintf "emphasis on a %s, only on a line, ticks or a note"
               (shape_name shape)))
      d.emphasis
  with Told -> ()

(** Guides left out that there would not have been. *)
let no_such_guide (d : t) (ps : part list) =
  List.filter_map
    (fun p ->
      if
        List.exists
          (fun (x : part) -> List.exists (fun g -> g.property = p) x.guides)
          ps
      then None
      else
        Some
          (Printf.sprintf
             "Nothing here shows anything by %s, so there is no guide to leave \
              out."
             (property_name p)))
    d.no_guide

(** Values of a step's own that no text here says. *)
let unsaid_steps ctx (d : t) =
  let states = List.map (fun (s : state_decl) -> s.state) d.states in
  let rec said (e : element) =
    List.filter_map (function Of_step (v, _) -> Some v | _ -> None) e.says
    @ List.concat_map said e.children
  in
  if d.steps = [] then []
  else
    match drawn_by ctx d with
    | exception Told -> []
    | parts ->
        let said = List.concat_map (fun (_, e) -> said e) (List.concat parts) in
        List.concat_map (fun (s : step) -> s.given) d.steps
        |> List.filter_map (fun (k, _, _) ->
            if List.mem k states || List.mem k said then None
            else Some (Printf.sprintf "Nothing says the step's %s." k))
        |> distinct

(** What of [style:] is not followed. It is a wish, and never a problem. *)
let unstyled (d : t) (ps : part list) =
  let ring = List.exists Ring.is_ring ps in
  List.filter_map
    (fun (s, _) ->
      if not (List.mem s Ring.styles) then
        Some
          (Printf.sprintf
             "The style \"%s\" is not followed: this version does not know it. \
              It knows: %s."
             s (Words.list Ring.styles))
      else if not ring then
        Some
          (Printf.sprintf
             "The style \"%s\" is not followed: this version draws so only \
              around a ring."
             s)
      else None)
    d.styles

(** What a ring, its notes and its pictures must be to be drawn. *)
let ringed ctx (d : t) (views : part list list) =
  match try drawn_by ctx d with Told -> [] with
  | [ part ] ->
      List.iter
        (fun (file, (e : element)) ->
          let say fmt = say ctx file e.line fmt in
          List.iter
            (function
              | [ (p : part) ] when Ring.is_ring p -> (
                  let ticks = of_shape Tick p.marks in
                  let n = List.length ticks in
                  match e.shape with
                  | Ring when n = 0 -> say "There are no ticks in the ring."
                  | Ring when List.mem "like a clock face" e.arranged && n <> 60
                    ->
                      say "A clock face has 60 ticks, and there are %d." n
                  | Ring when n > 200 ->
                      say "This version cannot draw %d ticks in a ring." n
                  | Note ->
                      List.iter
                        (fun m ->
                          (match m.key with
                          | Some (_, v)
                            when not
                                   (List.exists (fun t -> t.key = m.key) ticks)
                            ->
                              say "The note of %s has no ticks to be beside."
                                (show v)
                          | _ -> ());
                          List.iter
                            (fun c ->
                              if
                                c.text <> ""
                                && not (List.mem_assoc c.text Pictures.all)
                              then
                                say
                                  "This version cannot draw a picture of \
                                   \"%s\". It can draw: %s."
                                  c.text
                                  (Words.list (List.map fst Pictures.all)))
                            (of_shape Picture m.children))
                        (of_shape Note p.marks)
                  | _ -> ())
              | _ -> ())
            views)
        part
  | _ -> ()

(** The rules of a diagram that this version reads, for the layout. *)
let rules (d : t) =
  let read l = List.filter_map (fun (s, _) -> Layout.rule s) l in
  { Layout.must = read d.must; should = read d.should }

(** What [must:] and [should:] ask of a diagram. The places found are tried
    against each: one required and not met stops the drawing, and one wanted and
    not met is remarked on. *)
let arranged ctx (d : t) (views : part list list) : string list =
  let rings = List.exists (List.exists Ring.is_ring) views in
  let diagrams = rings || List.exists (List.exists Layout.is_diagram) views in
  let applies p r = if rings then Ring.applies p r else Layout.applies p r in
  let placed (p : part) =
    if rings then
      let l = Ring.make p in
      Ring.broken l
    else
      let l = Layout.make (rules d) p in
      Layout.broken l
  in
  let first = match views with (p :: _) :: _ -> Some p | _ -> None in
  let read required (s, line) =
    match (Layout.rule s, first) with
    | Some r, Some p when diagrams && applies p r ->
        if required && Layout.by_degree r then begin
          say ctx d.file line
            "\"%s\" is a matter of more and less. It can be wanted, under \
             \"should:\", and not required."
            s;
          None
        end
        else Some (s, r, line)
    | Some _, _ when diagrams ->
        say ctx d.file line "\"%s\" speaks of what this %s does not have." s
          (if rings then "drawing" else "diagram");
        None
    (* Without marks there is nothing to say it of, and why is said already. *)
    | Some _, None -> None
    | _ ->
        say ctx d.file line "\"%s\" cannot be read as a rule by this version." s;
        None
  in
  let must = List.filter_map (read true) d.must in
  let should = List.filter_map (read false) d.should in
  if (not diagrams) || ctx.sink.problems <> [] then []
  else if List.exists (fun ps -> List.length ps > 1) views then begin
    say ctx d.file d.line
      "This version cannot draw a diagram beside another visualization.";
    []
  end
  else
    List.concat_map
      (fun ps ->
        match placed (List.hd ps) with
        | exception Layout.Cannot what ->
            say ctx d.file d.line "This version cannot draw %s." what;
            []
        | broken ->
            List.iter
              (fun (s, r, line) ->
                match broken r with
                | [] -> ()
                | b :: _ ->
                    say ctx d.file line
                      "This version cannot draw it so that %s: %s." s b)
              must;
            List.concat_map
              (fun (s, r, line) ->
                match broken r with
                | [] -> []
                | b :: more ->
                    [
                      Printf.sprintf
                        "Wanted, and not met%s: %s. For one, %s.%s [line %d]"
                        (if Layout.by_degree r then " in full" else "")
                        s b
                        (match List.length more with
                        | 0 -> ""
                        | 1 -> " There is 1 more."
                        | n -> Printf.sprintf " There are %d more." n)
                        line;
                    ])
              should)
      views
    |> distinct

(** The places the layout settled, for what the tool chose. *)
let places (d : t) (ps : part list) =
  match ps with
  | [ p ] when Ring.is_ring p -> Ring.chosen d p
  | [ p ] when Layout.is_diagram p -> (
      match Layout.make (rules d) p with
      | exception Layout.Cannot _ -> []
      | { columns = _ :: _ as c; crossed; _ } ->
          [
            Printf.sprintf "the columns from the left: %s; arrows pass over %s"
              (Words.list (List.map fst c))
              (plural crossed "column");
          ]
      | _ -> [ "where each box goes" ])
  | _ -> []

(** What a subject in another model has that nothing here shows: whole kinds of
    thing, some of a kind, and what is said of each. *)
let unsaid_things (ps : part list) =
  List.concat_map
    (fun (p : part) ->
      let marks = every (fun _ -> true) p.marks in
      let joined =
        List.exists (fun m -> m.ends <> None && m.shape = Line) marks
      in
      List.concat_map
        (fun (thing, (t : table)) ->
          let of_thing m =
            match m.key with Some (k, _) -> k = thing | _ -> false
          in
          let here = List.filter of_thing marks in
          if thing = "pair" || t.records = [] then []
          else if here = [] then
            [
              (if thing = "step" && joined then
                 "Of the steps, only how many are between two participants is \
                  shown."
               else
                 Printf.sprintf "Nothing shows the %s."
                   (if thing = "branch" then "branches" else thing ^ "s"));
            ]
          else
            let name r =
              match
                get r (if thing = "branch" then "condition" else "name")
              with
              | Some v -> show v
              | None -> ""
            in
            (match
               List.filter
                 (fun r -> not (List.exists (fun m -> m.record = r) here))
                 t.records
             with
              | [] -> []
              | l ->
                  [
                    Printf.sprintf "Nothing shows %s: %s."
                      (match (thing, List.length l) with
                      | "branch", 1 -> "this branch"
                      | "branch", _ -> "these branches"
                      | _, 1 -> "this " ^ thing
                      | _ -> "these " ^ thing ^ "s")
                      (Words.list (List.map name l));
                  ])
            @ List.filter_map
                (fun (f : field) ->
                  let u = Printf.sprintf "the %s's %s" thing f.name in
                  if
                    List.mem u p.used
                    || not
                         (List.exists (fun r -> get r f.name <> None) t.records)
                  then None
                  else Some (Printf.sprintf "Nothing shows %s." u))
                t.fields)
        p.table.things)
    ps
  |> distinct

(** What [reader can:] says, of the visualization and of the template it uses. A
    task that nothing serves is a problem, and one served poorly a remark. *)
let tasks ctx (d : t) (views : part list list) : string list =
  match (subject ctx [] d, views) with
  | exception Told -> []
  | t, _ ->
      let own =
        List.filter_map
          (fun (n, a, _) ->
            match a with
            | Value_of f -> Option.map (fun f -> (n, f)) (field_of t f)
            | _ -> None)
          d.parameters
        @ List.filter_map
            (fun (s : state_decl) ->
              Option.map (fun f -> (s.state, f)) (state_field t s))
            d.states
      in
      let outer = match fillings ctx d with n :: _ -> n | [] -> [] in
      let from_template =
        match d.uses with
        | None -> []
        | Some (name, args, line) -> (
            match find ctx d.file line Template name with
            | exception Told -> []
            | tpl ->
                let names =
                  bind ctx ~from:d ~line ~into:tpl
                    ~outer:(outer @ (at_first ctx d).held)
                    t args
                  |> List.filter_map (fun (n, b) ->
                      match b with
                      | Field f | Value (f, _) | Unset f | Span (f, _, _) ->
                          Some (n, f)
                      | Absent -> None)
                in
                List.map (fun x -> (tpl.file, names, x)) tpl.tasks)
      in
      let all = from_template @ List.map (fun x -> (d.file, own, x)) d.tasks in
      let stepped = d.steps <> [] || d.made <> None in
      let unread = ref [] in
      let remarks =
        List.filter_map
          (fun (file, names, (s, line)) ->
            match Tasks.read s with
            | None ->
                unread := !unread @ [ s ];
                None
            | Some task -> (
                match Tasks.served ~stepped t names views task with
                | Tasks.Well -> None
                | Not why ->
                    say ctx file line "A reader cannot %s: %s." s why;
                    None
                | Poorly why ->
                    Some
                      (Printf.sprintf
                         "A reader can %s, and not easily: %s. [%sline %d]" s
                         why
                         (if file = d.file then "" else file ^ ", ")
                         line)))
          all
      in
      remarks @ Tasks.unchecked Tasks.of_marks !unread

let run (library : Library.t) (e : Library.entry) :
    report * (context * t) option =
  let ctx =
    { library; sink = { Reader.file = e.file; problems = [] }; read = [] }
  in
  let result name what remarks chosen held d =
    ({ name; what; problems = ctx.sink.problems; remarks; chosen; held }, d)
  in
  try
    let d = find ctx e.file e.node.line e.kind e.name in
    match d.kind with
    | Template ->
        template ctx d;
        result d.name "a template"
          [ "Checked in full only where it is used." ]
          [] 0
          (Some (ctx, d))
    | Transformation ->
        transformation ctx d;
        let unread = Tasks.unchecked [] (List.map fst d.tasks) in
        let tried = ctx.sink.problems = [] in
        let refusals = if tried then refusals ctx d else [] in
        result d.name "a transformation"
          (("Checked in full only where it is used." :: unread)
          @ List.concat refusals)
          [] (List.length refusals)
          (Some (ctx, d))
    | Visualization ->
        let d = effective ctx d in
        stepping ctx d;
        let views, unchecked = sound ctx d in
        let first = match views with v :: _ -> v | [] -> [] in
        shared ctx d first;
        colours ctx d first;
        musts ctx d first;
        (* Only of a sound body, which cannot contain itself. *)
        if ctx.sink.problems = [] then drawable ctx d;
        if ctx.sink.problems = [] then ringed ctx d views;
        let wanted = arranged ctx d views in
        let read = if ctx.sink.problems = [] then tasks ctx d views else [] in
        (* What rests on the body is tried only when the body is sound. *)
        let tried = ctx.sink.problems = [] in
        let refusals = if tried then refusals ctx d else [] in
        let held =
          if tried then expectations ctx d + List.length refusals else 0
        in
        let what =
          (if d.parts <> [] then
             "a visualization of " ^ plural (List.length d.parts) "part"
           else if d.steps <> [] then
             "a visualization in " ^ plural (List.length d.steps) "step"
           else if d.made <> None then
             "a visualization in " ^ plural (List.length first) "panel"
           else "a visualization")
          ^
          if List.length views > 1 then
            Printf.sprintf ", checked in %d views" (List.length views)
          else ""
        in
        result d.name what
          (unchecked
          @ (if tried then
               read @ wanted @ unstyled d first @ unsaid first
               @ unsaid_things first @ no_such_guide d first
               @ unsaid_steps ctx d
             else if d.expect <> [] || d.refused <> [] then
               [
                 "What is expected and refused was not tried, as there are \
                  problems.";
               ]
             else [])
          @ List.concat refusals)
          (if tried then chosen d first @ places d first else [])
          held
          (Some (ctx, d))
  with Told -> result e.name "not read" [] [] 0 None

let has words (r : report) =
  List.exists (fun (p : problem) -> Words.cut words p.text <> None) r.problems

(** A line this version cannot read, or something it cannot draw, is not a fault
    of the description. *)
let unread = has " cannot be read"

let undrawn = has "This version cannot draw "

let print (file : string) (r : report) =
  let section title = function
    | [] -> ""
    | l ->
        Printf.sprintf "\n%s (%d)\n%s" title (List.length l)
          (String.concat "" (List.map (fun s -> "  - " ^ s ^ "\n") l))
  in
  let where (p : problem) =
    Printf.sprintf "%s [%sline %d]" p.text
      (if p.file = file then "" else p.file ^ ", ")
      p.line
  in
  Printf.sprintf "%s (%s)\n%s%s%s\n%s\n" r.name r.what
    (section "Problems" (List.map where r.problems))
    (section "Remarks" r.remarks)
    (section "Chosen by the tool" r.chosen)
    (if unread r then
       "Not checked in full: some of it cannot be read by this version."
     else if undrawn r then
       "Not drawn: some of it cannot be drawn by this version."
     else if r.problems <> [] then "Not sound."
     else if r.held = 0 then "Sound."
     else
       Printf.sprintf "Sound. %s as written."
         (if r.held = 1 then "1 expectation came out"
          else Printf.sprintf "%d expectations came out" r.held))
