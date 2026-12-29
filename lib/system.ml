(** A subject in another model: one activity of a Vivace system, as things with
    fields. Only the names of those who take part and the activity itself are
    read. A line of the activity that cannot be read is a problem; the rest of
    the system is not looked into. *)

open Model
open Words

let verbs = [ "asks"; "tells"; "calls"; "gets from"; "sets in"; "updates" ]

let sorts =
  [
    ("users", "user");
    ("components", "component");
    ("external systems", "external system");
    ("entities", "entity");
  ]

(** The names of the system's participants, with the sort of each. *)
let participants (nodes : Source.node list) =
  List.concat_map
    (fun (n : Source.node) ->
      match key n.text with
      | Some (k, names) when List.mem_assoc k sorts ->
          let sort = List.assoc k sorts in
          let own =
            List.map
              (fun (c : Source.node) ->
                match key c.text with
                | Some (name, about) -> (name, sort, about)
                | None -> (c.text, sort, ""))
              n.children
          in
          (if names = "" then []
           else List.map (fun x -> (x, sort, "")) (split ", " names))
          @ own
      | _ -> [])
    nodes

type step = {
  order : int;
  who : string;
  whom : string;
  verb : string;
  words : string;
  gives : string option;
}

type branch = {
  after : int;  (** the step it is an ending of, by order *)
  condition : string;
  ending : string option;
  first : int;  (** its first step, by order *)
  last : int;  (** its last; before [first] when it has none *)
}

let words_field ?(ordered = false) name words =
  { name; words; number = false; ordered }

let distinct l =
  List.fold_left (fun a x -> if List.mem x a then a else a @ [ x ]) [] l

let read sink (nodes : Source.node list) (activity : Source.node) : table =
  let known = participants nodes in
  let named s =
    let same (x, _, _) =
      String.lowercase_ascii x = String.lowercase_ascii (without_article s)
    in
    Option.map (fun (x, _, _) -> x) (List.find_opt same known)
  in
  let steps = ref [] and branches = ref [] and count = ref 0 in
  let step_of text =
    match key text with
    | Some (head, words) when words <> "" -> (
        match
          List.filter_map
            (fun verb ->
              match cut (" " ^ verb ^ " ") head with
              | Some (a, b) -> (
                  match (named a, named b) with
                  | Some who, Some whom -> Some (who, verb, whom, words)
                  | _ -> None)
              | None -> None)
            verbs
        with
        | [ s ] -> Some s
        | _ -> None)
    | _ -> None
  in
  let unread (n : Source.node) =
    Reader.unread sink n "as part of an activity"
  in
  let rec line (n : Source.node) =
    match step_of n.text with
    | None -> unread n
    | Some (who, verb, whom, words) ->
        incr count;
        let order = !count in
        let gives =
          List.find_map
            (fun (c : Source.node) -> drop "gives: " c.text)
            n.children
        in
        steps := { order; who; whom; verb; words; gives } :: !steps;
        List.iter
          (fun (c : Source.node) ->
            match key c.text with
            | Some (("gives" | "ends" | "carries"), v) when v <> "" ->
                Reader.leaf sink c
            | Some (k, "") when drop "when " k <> None ->
                branch order (Option.get (drop "when " k)) c.children
            | _ -> unread c)
          n.children
  and branch after condition kids =
    let first = !count + 1 and place = List.length !branches in
    (* kept in the order they are written, though one may hold another *)
    branches :=
      !branches @ [ { after; condition; ending = None; first; last = 0 } ];
    let ending = ref None in
    List.iteri
      (fun i (c : Source.node) ->
        let ends =
          match c.text with
          | "stops" | "continues" -> Some c.text
          | t -> Option.map (fun a -> "goes to " ^ a) (drop "goes to: " t)
        in
        if ends <> None && i = List.length kids - 1 then begin
          Reader.leaf sink c;
          ending := ends
        end
        else line c)
      kids;
    branches :=
      List.mapi
        (fun i b ->
          if i = place then { b with ending = !ending; last = !count } else b)
        !branches
  in
  let starter = ref None and goal = ref None in
  List.iter
    (fun (n : Source.node) ->
      match key n.text with
      | Some ("started by", v) when v <> "" ->
          Reader.leaf sink n;
          starter := Some v
      | Some ("goal", v) when v <> "" ->
          Reader.leaf sink n;
          goal := Some v
      | Some (("about" | "achieves" | "needs" | "concerns"), v) when v <> "" ->
          Reader.leaf sink n
      | _ -> line n)
    activity.children;
  let steps = List.rev !steps in
  let branches = !branches in
  let number n = Number (float_of_int n) in
  let taking =
    List.filter
      (fun (x, _, _) -> List.exists (fun s -> s.who = x || s.whom = x) steps)
      known
  in
  let names = List.map (fun (x, _, _) -> x) taking in
  let table name fields records =
    { table = name; fields; records; values = []; items = None; things = [] }
  in
  let field_words f records =
    distinct
      (List.filter_map
         (fun r -> match get r f with Some (Word w) -> Some w | _ -> None)
         records)
  in
  let counted name = { name; words = []; number = true; ordered = true } in
  let optional k = function Some v -> [ (k, Word v) ] | None -> [] in
  let participant =
    let records =
      List.map
        (fun (x, sort, about) ->
          [ ("name", Word x); ("sort", Word sort) ]
          @ if about = "" then [] else [ ("description", Word about) ])
        taking
    in
    table "participant"
      [
        words_field "name" names;
        words_field "sort" (field_words "sort" records);
        words_field "description" (field_words "description" records);
      ]
      records
  in
  let step =
    let records =
      List.map
        (fun s ->
          [
            ("who acts", Word s.who);
            ("who is addressed", Word s.whom);
            ("verb", Word s.verb);
            ("words", Word s.words);
            ("order of the steps", number s.order);
          ]
          @ optional "answer" s.gives)
        steps
    in
    table "step"
      [
        words_field "who acts" names;
        words_field "who is addressed" names;
        words_field "verb" (field_words "verb" records);
        words_field "words" (field_words "words" records);
        counted "order of the steps";
        words_field "answer" (field_words "answer" records);
      ]
      records
  in
  let branch =
    let records =
      List.map
        (fun b ->
          [ ("condition", Word b.condition) ]
          @ optional "ending" b.ending
          (* not fields: what the branch's steps are *)
          @ [
              ("@after", number b.after);
              ("@first", number b.first);
              ("@last", number b.last);
            ])
        branches
    in
    table "branch"
      [
        words_field "condition" (field_words "condition" records);
        words_field "ending" (field_words "ending" records);
      ]
      records
  in
  let pair =
    let of_step s =
      if s.who < s.whom then (s.who, s.whom) else (s.whom, s.who)
    in
    let pairs =
      distinct
        (List.filter_map
           (fun s -> if s.who = s.whom then None else Some (of_step s))
           steps)
    in
    table "pair"
      [ counted "how many steps are between them" ]
      (List.map
         (fun p ->
           [
             ("@one", Word (fst p));
             ("@other", Word (snd p));
             ( "how many steps are between them",
               number (List.length (List.filter (fun s -> of_step s = p) steps))
             );
           ])
         pairs)
  in
  {
    table = "activity";
    fields = [];
    records = [];
    values =
      List.filter_map
        (fun (k, v) -> Option.map (fun v -> (k, Word v)) v)
        [ ("goal", !goal); ("started by", !starter) ];
    items = None;
    things =
      [
        ("participant", participant);
        ("step", step);
        ("branch", branch);
        ("pair", pair);
      ];
  }
