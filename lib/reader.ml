(** From an outline to the model. A line that cannot be read is a problem; it is
    never passed over. *)

open Model
open Words

type sink = { file : string; mutable problems : problem list }

let problem sink line fmt =
  Printf.ksprintf
    (fun text ->
      let p = { file = sink.file; line; text; reason = text } in
      if not (List.mem p sink.problems) then
        sink.problems <- sink.problems @ [ p ])
    fmt

(** A problem whose bare cause, which a [because:] is compared with, is given
    apart from what is said. *)
let refuse sink line ~reason fmt =
  Printf.ksprintf
    (fun text ->
      let p = { file = sink.file; line; text; reason } in
      if not (List.mem p sink.problems) then
        sink.problems <- sink.problems @ [ p ])
    fmt

let unread sink (n : Source.node) where =
  problem sink n.line "\"%s\" cannot be read %s by this version." n.text where

(** Nothing is read beneath this line, so what stands there is a problem. *)
let leaf sink (n : Source.node) =
  List.iter
    (fun (c : Source.node) ->
      problem sink c.line
        "\"%s\" cannot be read beneath \"%s\" by this version." c.text n.text)
    n.children

(** A name given to two things of one sort: only one would be used. *)
let named_twice sink what names =
  List.iteri
    (fun i (name, line) ->
      if
        List.exists
          (fun (x, _) -> x = name)
          (List.filteri (fun j _ -> j < i) names)
      then problem sink line "Two %s are called \"%s\"." what name)
    names

let term s =
  match (quoted s, drop "the step's " s) with
  | Some q, _ -> Literal q
  | None, Some v -> Of_step (v, false)
  | None, None -> (
      match drop "the sum of " s with
      | Some rest -> (
          match cut " in the " rest with
          | Some (m, p) -> Sum (m, Some p)
          | None -> Sum (rest, None))
      | None -> (
          match cut " in the " s with
          | Some (m, p) -> In (without_article m, p)
          | None -> (
              match Option.bind (drop "the " s) (cut "'s ") with
              | Some (thing, f) -> Of_thing (thing, f)
              | None -> Name (without_article s))))

(** The terms of a text: after a comma they are run together, and [and] puts a
    space between two. *)
let terms s =
  split "," s
  |> List.concat_map (fun part ->
      match split " and " part with
      | [] -> []
      | first :: rest ->
          let t0 = term first in
          let carried t =
            match (t0, term t) with
            | Of_step _, Name n -> Of_step (n, true)
            | _, x -> x
          in
          t0 :: List.concat_map (fun t -> [ Literal " "; carried t ]) rest)

(** Two spaces where [and] meets words in quotes that begin or end with one. *)
let spaces sink line terms =
  let rec go = function
    | Literal a :: Literal " " :: _
      when a <> "" && a.[String.length a - 1] = ' ' ->
        problem sink line
          "\"and\" puts a space after \"%s\", which ends in one already." a
    | Literal " " :: Literal b :: _ when b <> "" && b.[0] = ' ' ->
        problem sink line
          "\"and\" puts a space before \"%s\", which begins with one already." b
    | _ :: r -> go r
    | [] -> ()
  in
  go terms

let property = function
  | "across" -> Some Across
  | "up" -> Some Up
  | "length" -> Some Length
  | "colour" -> Some Colour
  | "strength" -> Some Strength
  | "outline" -> Some Outline
  | "fill" -> Some Fill
  | "down" -> Some Down
  | "shape" | "shape of the top" -> Some Shape
  | "thickness" -> Some Thickness
  | _ -> None

(** [user is rounded, component is square]. *)
let for_each s =
  let parts = List.map (cut " is ") (split ", " s) in
  if List.mem None parts then None
  else Some (For_each (List.filter_map Fun.id parts))

(** [inside is full, outside is faint], [that cell is heavy, others are thin],
    [the looked-at cell is filled when found is yes]. *)
let levels shape s =
  let mark = shape_name shape in
  match split ", " s with
  | [ a; b ] -> (
      match (drop "inside is " a, drop "outside is " b) with
      | Some x, Some y -> Some (Inside (x, y))
      | _ -> (
          match (drop ("that " ^ mark ^ " is ") a, drop "others are " b) with
          | Some x, Some y -> Some (That (x, y))
          | _ -> None))
  | [ a ] -> (
      match Option.bind (drop "the " a) (cut (" " ^ mark ^ " is ")) with
      | Some (who, rest) -> (
          match
            Option.map (fun (l, c) -> (l, cut " is " c)) (cut " when " rest)
          with
          | Some (level, Some (st, v)) ->
              let who = String.map (fun c -> if c = '-' then ' ' else c) who in
              Some (When (who, level, st, v))
          | _ -> None)
      | None -> None)
  | _ -> None

let rec element sink ?(inside : string option) (n : Source.node) :
    element option =
  let head, rest =
    match split "," n.text with h :: r -> (h, r) | [] -> (n.text, [])
  in
  let shape_and_each =
    match head with
    | "an upright line" -> Some (Upright_line, None, None)
    | "a text at the last point" -> Some (Text, None, Some Last_point)
    | "a text beside it" -> Some (Text, None, Some Beside)
    | "a text at the top" -> Some (Text, None, Some Top)
    | "a text inside" -> Some (Text, None, Some Within)
    | "a text above the row" -> Some (Text, None, Some Above)
    | "a text below the row" -> Some (Text, None, Some Below)
    | "a row of cells" -> Some (Cell, None, None)
    | "a panel for each step" -> Some (Panel, Some Each_step, None)
    | "the source's elements" -> Some (Source_elements, None, None)
    | "a column for each participant" ->
        Some (Column, Some (Each_thing ("participant", All)), None)
    | "a box for each participant" ->
        Some (Box, Some (Each_thing ("participant", All)), None)
    | "an arrow for each step" ->
        Some (Arrow, Some (Each_thing ("step", All)), None)
    | "a frame for each branch" ->
        Some (Frame, Some (Each_thing ("branch", All)), None)
    | "a frame for each branch that has steps" ->
        Some (Frame, Some (Each_thing ("branch", With_steps)), None)
    | "a line for each pair of participants with a step between them" ->
        Some (Line, Some (Each_thing ("pair", All)), None)
    | "a text for each branch that has no steps" ->
        Some (Text, Some (Each_thing ("branch", Without_steps)), None)
    | "a text along it" -> Some (Text, None, Some Along)
    | "a text in its corner" -> Some (Text, None, Some Corner)
    | "a text at its foot" -> Some (Text, None, Some Foot)
    | "a text in the centre of the ring" -> Some (Text, None, Some Centre)
    | "a text" -> Some (Text, None, None)
    | "a ring" -> Some (Ring, None, None)
    | "its picture" -> Some (Picture, None, None)
    | _ -> (
        match
          ( drop "a line for each " head,
            drop "a bar for each " head,
            drop "through a point for each record of the " head )
        with
        | Some f, _, _ -> Some (Line, Some (Each f), None)
        | _, Some f, _ -> Some (Bar, Some (Each f), None)
        | _ when drop "a note for each " head <> None ->
            Some
              ( Note,
                Option.map (fun f -> Each f) (drop "a note for each " head),
                None )
        | _
          when Option.bind (drop "a tick for each " head) (cut " of each ")
               <> None ->
            Some
              ( Tick,
                Option.map
                  (fun (u, f) -> Each_unit (u, f))
                  (Option.bind (drop "a tick for each " head) (cut " of each ")),
                None )
        | _, _, Some owner ->
            if inside <> Some owner then
              problem sink n.line
                "\"of the %s\" does not name what the line is drawn for%s."
                owner
                (match inside with Some i -> ", which is " ^ i | None -> "");
            Some (Point, Some Each_record, None)
        | _ -> None)
  in
  match shape_and_each with
  | None ->
      unread sink n "as something to draw";
      None
  | Some (shape, each, place) ->
      let order = ref None and title = ref false and down = ref false in
      let each = ref each and arranged = ref [] in
      let arrange m = arranged := !arranged @ [ m ] in
      List.iter
        (fun m ->
          match (m, drop "in order of " m) with
          | _, Some t -> order := Some (term t, false)
          | _ when shape = Cell && drop "one for each " m <> None ->
              each := Option.map (fun f -> Each_item f) (drop "one for each " m)
          | "in order", _ when shape = Cell || shape = Panel -> arrange m
          | ("left to right" | "wrapping"), _ when shape = Panel -> arrange m
          | ("in order" | "clockwise from the top"), _ when shape = Tick ->
              arrange m
          | "like a clock face", _ when shape = Ring -> arrange m
          | "large", _ when shape = Text -> arrange m
          | "with view state as it is at that step", _
            when shape = Source_elements ->
              arrange m
          | "most first", _ | "least first", _ -> (
              match !order with
              | Some (t, _) -> order := Some (t, m = "most first")
              | None ->
                  problem sink n.line "\"%s\" has no \"in order of\" before it."
                    m)
          | "top to bottom", _ when shape = Bar -> down := true
          | "its title", _ when shape = Text -> title := true
          | _ ->
              problem sink n.line "\"%s\" cannot be read here by this version."
                m)
        rest;
      if shape = Bar && not !down then
        problem sink n.line
          "Say how the bars are placed. This version reads \"top to bottom\".";
      if
        shape = Tick
        && List.sort_uniq compare !arranged
           <> [ "clockwise from the top"; "in order" ]
      then
        problem sink n.line
          "Say how the ticks are placed. This version reads \"in order, \
           clockwise from the top\".";
      if shape = Cell && !each = None then
        problem sink n.line
          "Say what there is a cell for, as in \"one for each number\".";
      if shape = Source_elements && !arranged = [] then
        problem sink n.line
          "Say which view state the source's elements are in. This version \
           reads \"with view state as it is at that step\".";
      let each = !each in
      let showings = ref [] and says = ref [] and children = ref [] in
      let relations = ref [] in
      let relation (c : Source.node) =
        match
          ( shape,
            c.text,
            drop "from the column of " c.text,
            drop "to the column of " c.text )
        with
        | Arrow, _, Some f, _ -> Some (From f)
        | Arrow, _, _, Some f -> Some (To f)
        | Frame, "around the arrows of the branch's steps", _, _ -> Some Around
        | Line, "joins their two boxes", _, _ -> Some Joins
        | Text, "beneath the arrow of the branch's step", _, _ -> Some Beneath
        | Note, "beside its ticks, outside the ring", _, _ -> Some Its_ticks
        | _ -> None
      in
      let inner = match each with Some (Each f) -> Some f | _ -> None in
      List.iter
        (fun (c : Source.node) ->
          let shows = cut " shows " c.text and said = drop "says " c.text in
          if shows <> None || said <> None then leaf sink c;
          match (shows, said) with
          | None, None when relation c <> None ->
              leaf sink c;
              let r = Option.get (relation c) in
              let sort = function
                | From _ -> 0
                | To _ -> 1
                | Around | Joins | Beneath | Its_ticks -> 2
              in
              if List.exists (fun (x, _) -> sort x = sort r) !relations then
                problem sink c.line "Where the %s goes is given twice."
                  (shape_name shape);
              relations := !relations @ [ (r, c.line) ]
          | _, Some _ when shape <> Text ->
              problem sink c.line
                "%s says nothing itself. Its words go in a text beneath it."
                (String.capitalize_ascii
                   ((if shape = Upright_line || shape = Arrow then "an "
                     else "a ")
                   ^ shape_name shape))
          | _, Some t ->
              if !says <> [] then
                problem sink c.line "What the text says is given twice.";
              says := terms t;
              spaces sink c.line !says
          | Some (p, t), None -> (
              match property p with
              | None -> unread sink c "as a property that shows something"
              | Some property ->
                  if
                    List.exists
                      (fun (s : showing) -> s.property = property)
                      !showings
                  then problem sink c.line "What %s shows is given twice." p;
                  let t, from_zero =
                    match drop_end ", from 0" t with
                    | Some t -> (t, true)
                    | None -> (t, false)
                  in
                  let t, lv =
                    match (levels_of property, cut ": " t) with
                    | [], _ -> (t, None)
                    | _, None ->
                        problem sink c.line
                          (if property = Shape then
                             "Say how %s shows %s, as in \"user is %s, \
                              component is %s\"."
                           else
                             "Say how %s shows %s, as in \"inside is %s, \
                              outside is %s\".")
                          p t
                          (List.nth (levels_of property) 0)
                          (List.nth (levels_of property) 1);
                        (t, None)
                    | known, Some (t, l) -> (
                        match
                          if property = Shape then for_each l
                          else levels shape l
                        with
                        | None ->
                            unread sink c "as levels";
                            (t, None)
                        | Some lv ->
                            let words =
                              match lv with
                              | Inside (a, b) | That (a, b) -> [ a; b ]
                              | When (_, a, _, _) -> [ a ]
                              | For_each l -> List.map snd l
                            in
                            List.iter
                              (fun w ->
                                if not (List.mem w known) then
                                  problem sink c.line
                                    "%s is %s, and \"%s\" is none of these." p
                                    (String.concat " or " known)
                                    w)
                              words;
                            (t, Some lv))
                  in
                  showings :=
                    !showings
                    @ [
                        {
                          property;
                          term = term t;
                          from_zero;
                          levels = lv;
                          at = c.line;
                        };
                      ])
          | None, None ->
              children :=
                !children @ Option.to_list (element sink ?inside:inner c))
        n.children;
      if shape = Text && !says = [] then
        problem sink n.line "The text does not say anything.";
      Some
        {
          shape;
          each;
          place;
          order = !order;
          showings = !showings;
          says = (if shape = Picture then [ Name "picture" ] else !says);
          title = !title;
          arranged = !arranged;
          relations = !relations;
          children = !children;
          line = n.line;
        }

let arguments sink (nodes : Source.node list) =
  List.filter_map
    (fun (n : Source.node) ->
      match key n.text with
      | Some (name, given) when given <> "" ->
          leaf sink n;
          Some { name; given; at = n.line }
      | _ ->
          unread sink n "as NAME: VALUE";
          None)
    nodes

(** [NAME: MEASURE for each A and B], over a table headed [A \ B]. *)
let table sink (n : Source.node) =
  let cells (r : Source.node) =
    leaf sink r;
    match Option.bind (drop "|" r.text) (drop_end "|") with
    | Some inner -> Some (List.map String.trim (String.split_on_char '|' inner))
    | None ->
        unread sink r "as a row of a table";
        None
  in
  let heading =
    match key n.text with
    | Some (name, rest) -> (
        match cut " for each " rest with
        | Some (measure, by) ->
            Option.map (fun (a, b) -> (name, measure, a, b)) (cut " and " by)
        | None -> None)
    | None -> None
  in
  match (heading, List.filter_map cells n.children) with
  | None, _ ->
      unread sink n "as \"NAME: MEASURE for each A and B\"";
      None
  | _, [] ->
      problem sink n.line "There is no table beneath this line.";
      None
  | Some (name, measure, down, across), (corner :: columns) :: rows ->
      if corner <> Printf.sprintf "%s \\ %s" down across then
        problem sink n.line
          "The table's corner says \"%s\", and the line above it \"%s \\ %s\"."
          corner down across;
      let twice l =
        List.find_opt (fun x -> List.length (List.filter (( = ) x) l) > 1) l
      in
      let firsts =
        List.filter_map (function r :: _ -> Some r | [] -> None) rows
      in
      List.iter
        (fun l ->
          Option.iter
            (problem sink n.line
               "\"%s\" heads two rows or columns of the table.")
            (twice l))
        [ columns; firsts ];
      let records =
        List.concat_map
          (function
            | [] -> []
            | row :: values ->
                if List.length values <> List.length columns then begin
                  problem sink n.line "The row %s has %d values for %d columns."
                    row (List.length values) (List.length columns);
                  []
                end
                else
                  List.concat
                    (List.map2
                       (fun c v ->
                         match Words.number v with
                         | Some f when Float.is_finite f ->
                             [
                               [
                                 (down, Word row);
                                 (across, Word c);
                                 (measure, Number f);
                               ];
                             ]
                         | _ ->
                             problem sink n.line
                               "\"%s\", for %s and %s, is not a number." v row c;
                             [])
                       columns values))
          rows
      in
      let words name words ordered = { name; words; number = false; ordered } in
      Some
        {
          table = name;
          fields =
            [
              words down firsts false;
              words across columns true;
              { name = measure; words = []; number = true; ordered = true };
            ];
          records;
          values = [];
          items = None;
          things = [];
        }
  | Some _, [] :: _ -> None

(** [NAME:], over a table with a row for each record and its fields across the
    top. With [NAME, in order:], the rows are in order, and so is the first
    field. *)
let sheet sink (n : Source.node) name =
  let name, in_order =
    match drop_end ", in order" name with
    | Some x -> (x, true)
    | None -> (name, false)
  in
  let row (r : Source.node) =
    leaf sink r;
    match Option.bind (drop "|" r.text) (drop_end "|") with
    | Some inner ->
        Some (r.line, List.map String.trim (String.split_on_char '|' inner))
    | None ->
        unread sink r "as a row of a table";
        None
  in
  match List.filter_map row n.children with
  | [] | [ _ ] ->
      problem sink n.line "There are no rows in the table beneath this line.";
      None
  | (top, heads) :: rows ->
      let repeated l =
        List.find_opt (fun x -> List.length (List.filter (( = ) x) l) > 1) l
      in
      Option.iter
        (problem sink top "\"%s\" heads two columns of the table.")
        (repeated heads);
      if List.mem "" heads then
        problem sink top "A column of the table has no name.";
      let rows =
        List.filter
          (fun (line, cells) ->
            let same = List.length cells = List.length heads in
            if not same then
              problem sink line "This row has %d values for %d columns."
                (List.length cells) (List.length heads);
            List.iteri
              (fun i c ->
                if c = "" && same then
                  problem sink line "This row has no %s." (List.nth heads i))
              cells;
            same)
          rows
      in
      let columns =
        List.mapi
          (fun i head ->
            let cells = List.map (fun (l, c) -> (l, List.nth c i)) rows in
            let read s =
              match Words.number s with
              | Some f when Float.is_finite f -> Some f
              | _ -> None
            in
            let number =
              cells <> [] && List.for_all (fun (_, c) -> read c <> None) cells
            in
            (if not number then
               match List.find_opt (fun (_, c) -> read c <> None) cells with
               | Some (l, c) ->
                   problem sink l
                     "%s is \"%s\" here and words elsewhere. This version \
                      reads a column of one or the other."
                     head c
               | None -> ());
            let words = List.map snd cells in
            (if i = 0 && in_order then
               match repeated words with
               | Some w ->
                   problem sink n.line
                     "The rows are in order, and \"%s\" begins two of them." w
               | None -> ());
            {
              name = head;
              number;
              ordered = number || (i = 0 && in_order);
              words =
                (if number then []
                 else
                   List.fold_left
                     (fun a x -> if List.mem x a then a else a @ [ x ])
                     [] words);
            })
          heads
      in
      Some
        {
          table = name;
          fields = columns;
          records =
            List.map
              (fun (_, cells) ->
                List.map2
                  (fun (f : field) c ->
                    ( f.name,
                      match if f.number then Words.number c else None with
                      | Some x -> Number x
                      | None -> Word c ))
                  columns cells)
              rows;
          values = [];
          items = None;
          things = [];
        }

(** A value: a number, or words. *)
let value s =
  match Words.number s with
  | Some f when Float.is_finite f -> Number f
  | _ -> Word s

(** The subject: tables; lists, as [numbers: 2, 5, 8]; and single values, as
    [target: 23]. A list gives a record for each item, with the item under the
    list's name less its last s, and its position, counted from 1. *)
let subject sink (kids : Source.node list) =
  let tables, values =
    List.partition_map
      (fun (n : Source.node) ->
        match (key n.text, n.children) with
        | Some (name, v), [] when v <> "" -> (
            match split ", " v with
            | [ one ] -> Right (Some (name, value one))
            | items -> (
                match drop_end "s" name with
                | Some item when item <> "" ->
                    let vs = List.map value items in
                    let number =
                      List.for_all (function Number _ -> true | _ -> false) vs
                    in
                    if
                      (not number)
                      && List.exists
                           (function Number _ -> true | _ -> false)
                           vs
                    then
                      problem sink n.line
                        "The items of %s are numbers and words. This version \
                         reads one or the other."
                        name;
                    Left
                      (Some
                         {
                           table = name;
                           fields =
                             [
                               {
                                 name = item;
                                 words = (if number then [] else items);
                                 number;
                                 ordered = true;
                               };
                               {
                                 name = "position";
                                 words = [];
                                 number = true;
                                 ordered = true;
                               };
                             ];
                           records =
                             List.mapi
                               (fun i v ->
                                 [
                                   (item, v);
                                   ("position", Number (float_of_int (i + 1)));
                                 ])
                               vs;
                           values = [];
                           items = Some item;
                           things = [];
                         })
                | _ ->
                    problem sink n.line
                      "A list is named in the plural, as in \"numbers\", so \
                       that each item has a name.";
                    Left None))
        | Some (name, ""), first :: _
          when cut " \\ " first.text = None && drop "|" first.text <> None ->
            Left (sheet sink n name)
        | _ -> Left (table sink n))
      kids
  in
  let tables = List.filter_map Fun.id tables
  and values = List.filter_map Fun.id values in
  match tables with
  | t :: rest -> { t with values } :: rest
  | [] when values <> [] ->
      [
        {
          table = "";
          fields = [];
          records = [];
          values;
          items = None;
          things = [];
        };
      ]
  | [] -> []

let state_decl sink (s : Source.node) =
  leaf sink s;
  let read =
    match key s.text with
    | Some (k, r) -> (
        let d kind holds first =
          Some { state = k; holds; kind; first; state_at = s.line }
        in
        match
          ( Option.bind (drop "a range of " r) (cut ", at first "),
            drop_end ", if any" r,
            drop "yes or no, at first " r,
            cut ", at first " r )
        with
        | Some (f, v), _, _, _ ->
            Option.bind (drop_end "s" f) (fun f -> d A_range f v)
        | _, Some f, _, _ -> d Maybe (without_article f) "none"
        | _, _, Some v, _ -> d Yes_or_no "" v
        | _, _, _, Some (f, v) -> d A_value (without_article f) v
        | _ -> None)
    | None -> None
  in
  if read = None then
    unread sink s
      "as \"NAME: a FIELD, at first VALUE\", \"a FIELD, if any\", \"a range of \
       FIELDs, at first A to B\" or \"yes or no, at first VALUE\"";
  read

let step sink (n : Source.node) =
  if key n.text <> None then begin
    unread sink n "as the name of a step";
    None
  end
  else
    Some
      {
        step = n.text;
        step_at = n.line;
        given =
          List.filter_map
            (fun (c : Source.node) ->
              match key c.text with
              | Some (k, v) when v <> "" && c.children = [] ->
                  Some (k, v, c.line)
              | _ ->
                  unread sink c "as \"NAME: VALUE\"";
                  None)
            n.children;
      }

let accepts = function
  | "a list of records" -> Some Records
  | "an ordered field of the records" -> Some Ordered_field
  | "a number field of the records" -> Some Number_field
  | "a field of the records" -> Some Any_field
  | s -> (
      match (drop "a " s, drop "an " s) with
      | Some f, _ | _, Some f ->
          if String.contains f ',' then None else Some (Value_of f)
      | _ -> None)

let response sink (n : Source.node) =
  leaf sink n;
  let read =
    match Option.bind (drop "when a " n.text) (cut " is pressed: ") with
    | Some (shape, result) -> (
        match (shape_named shape, cut " becomes the " result) with
        | Some pressed, Some (state, from) ->
            Option.map
              (fun takes -> { pressed; state; takes; at = n.line })
              (drop (shape ^ "'s ") from)
        | _ -> None)
    | None -> None
  in
  if read = None then unread sink n "as what a press does";
  read

let emphasis sink (n : Source.node) =
  leaf sink n;
  let weight = function
    | "strong" -> Some Strong
    | "quiet" -> Some Quiet
    | _ -> None
  in
  let read =
    match cut ", " n.text with
    | Some (what, w) -> (
        match
          ( weight w,
            drop "other " what,
            Option.bind (drop "the " what) (cut " of ") )
        with
        | Some w, Some shapes, _ ->
            Option.map (fun s -> [ (s, None, w, n.line) ]) (shapes_named shapes)
        | Some w, None, Some (shapes, v) ->
            (* There are several ticks for one value, and one of the rest. *)
            let named = function
              | "ticks" -> Some Tick
              | "tick" -> None
              | s -> shape_named s
            in
            let l = List.map named (split " and " shapes) in
            if List.mem None l then None
            else Some (List.map (fun s -> (Option.get s, Some v, w, n.line)) l)
        | _ -> None)
    | None -> None
  in
  if read = None then unread sink n "as emphasis";
  Option.value ~default:[] read

let refused sink (n : Source.node) =
  match (key n.text, n.children) with
  | Some (k, v), [ c ] when v <> "" -> (
      leaf sink c;
      match drop "because: " c.text with
      | Some why -> Some (k, v, why, n.line)
      | None ->
          unread sink c "as \"because: REASON\"";
          None)
  | _ ->
      unread sink n "as something refused, with one \"because:\" beneath it";
      None

let start (n : Source.node) =
  match
    ( drop "template " n.text,
      drop "visualization " n.text,
      drop "transformation " n.text )
  with
  | Some name, _, _ -> Some (Template, name)
  | _, Some name, _ -> Some (Visualization, name)
  | _, _, Some name -> Some (Transformation, name)
  | _ -> None

(** A description with nothing in it. *)
let blank kind name file line : t =
  {
    kind;
    name;
    file;
    line;
    parameters = [];
    uses = None;
    message = None;
    subject = No_subject;
    elements = [];
    emphasis = [];
    styles = [];
    no_guide = [];
    states = [];
    steps = [];
    controls = None;
    made = None;
    intent = None;
    tasks = [];
    takes = None;
    gives = None;
    kept = [];
    left_out = [];
    must = [];
    should = [];
    parts = [];
    additions = [];
    shared = [];
    expect = [];
    refused = [];
  }

let read sink kind name (n : Source.node) : t =
  let d =
    ref
      {
        (blank kind name sink.file n.line) with
        kind;
        name;
        file = sink.file;
        line = n.line;
        parameters = [];
        uses = None;
        message = None;
        subject = No_subject;
        elements = [];
        emphasis = [];
        styles = [];
        no_guide = [];
        states = [];
        parts = [];
        additions = [];
        shared = [];
        expect = [];
        refused = [];
      }
  in
  let has k =
    List.exists
      (fun (x : Source.node) ->
        match key x.text with Some (y, _) -> y = k | None -> false)
      n.children
  in
  (* What would be read and then not used is refused where it stands. *)
  let made = kind = Visualization && has "from" in
  let misplaced k =
    let words = [ "about"; "intent"; "reader can" ] in
    let only l = not (List.mem k (words @ l)) in
    match kind with
    | Template when only [ "parameters" ] -> Some "in a template"
    | Transformation
      when only [ "from"; "to"; "kept"; "left out"; "must"; "refused" ] ->
        Some "in a transformation"
    | Visualization
      when made && only [ "from"; "by"; "message"; "expect"; "refused" ] ->
        Some "in a visualization made from another"
    | Visualization
      when has "side by side" && List.mem k [ "emphasis"; "guides" ] ->
        Some "in a visualization of parts side by side"
    | _ -> None
  in
  let seen = ref [] in
  let once k line =
    if List.mem k !seen then problem sink line "\"%s:\" is given twice." k;
    seen := k :: !seen
  in
  let each f nodes = List.filter_map (f sink) nodes in
  List.iter
    (fun (c : Source.node) ->
      match key c.text with
      | Some (k, rest) -> (
          if drop "when " k = None then once k c.line;
          match (k, rest, c.children) with
          | _ when misplaced k <> None ->
              problem sink c.line "\"%s:\" cannot be read %s by this version." k
                (Option.get (misplaced k))
          | "intent", r, [] when r <> "" -> d := { !d with intent = Some r }
          | "about", r, [] when r <> "" -> ()
          | "from", r, [] when r <> "" && kind = Transformation ->
              d := { !d with takes = Some (r, c.line) }
          | "to", r, [] when r <> "" && kind = Transformation ->
              d := { !d with gives = Some (r, c.line) }
          | "from", r, [] when r <> "" && kind = Visualization ->
              let by =
                List.find_map
                  (fun (x : Source.node) ->
                    match key x.text with
                    | Some ("by", b) when b <> "" -> Some b
                    | _ -> None)
                  n.children
              in
              d :=
                { !d with made = Some (r, Option.value by ~default:"", c.line) };
              if by = None then
                problem sink c.line
                  "Say by what it is made, as in \"by: NAME\"."
          | "by", r, [] when r <> "" && kind = Visualization ->
              if
                not
                  (List.exists
                     (fun (x : Source.node) ->
                       match key x.text with
                       | Some ("from", _) -> true
                       | _ -> false)
                     n.children)
              then
                problem sink c.line
                  "Say what it is made from, as in \"from: NAME\"."
          | "kept", r, [] when r <> "" && kind = Transformation ->
              d :=
                {
                  !d with
                  kept = List.map (fun k -> (k, c.line)) (split ", " r);
                }
          | "left out", "", kids when kind = Transformation ->
              let left_out =
                List.filter_map
                  (fun (x : Source.node) ->
                    match x.children with
                    | [ b ] when drop "because: " b.text <> None ->
                        leaf sink b;
                        Some
                          (x.text, Option.get (drop "because: " b.text), x.line)
                    | _ ->
                        unread sink x
                          "as something left out, with one \"because:\" \
                           beneath it";
                        None)
                  kids
              in
              d := { !d with left_out }
          | ("must" | "should"), "", kids ->
              let rules =
                List.map
                  (fun (x : Source.node) ->
                    leaf sink x;
                    (x.text, x.line))
                  kids
              in
              d :=
                if k = "must" then { !d with must = rules }
                else { !d with should = rules }
          | "steps", "", kids -> d := { !d with steps = each step kids }
          | "viewer can", r, [] when r <> "" ->
              d := { !d with controls = Some (split ", " r, c.line) }
          | "reader can", r, [] when r <> "" ->
              d := { !d with tasks = [ (r, c.line) ] }
          | "reader can", "", kids when kids <> [] ->
              d :=
                {
                  !d with
                  tasks =
                    List.map
                      (fun (x : Source.node) ->
                        leaf sink x;
                        (x.text, x.line))
                      kids;
                }
          | "message", r, [] when r <> "" ->
              d := { !d with message = Some (r, c.line) }
          | "parameters", "", kids ->
              let parameters =
                List.filter_map
                  (fun (p : Source.node) ->
                    leaf sink p;
                    match
                      Option.map (fun (k, t) -> (k, accepts t)) (key p.text)
                    with
                    | Some (k, Some a) -> Some (k, a, p.line)
                    | _ ->
                        unread sink p "as a parameter";
                        None)
                  kids
              in
              d := { !d with parameters }
          | "uses", r, kids when r <> "" ->
              d := { !d with uses = Some (r, arguments sink kids, c.line) }
          | "subject", "", kids ->
              d := { !d with subject = Own (subject sink kids) }
          | "subject", r, [] when drop "that of " r <> None ->
              d :=
                {
                  !d with
                  subject = That_of (Option.get (drop "that of " r), c.line);
                }
          | "subject", r, []
            when Option.bind (drop "activity " r) (cut ", of system ") <> None
            ->
              let a, s =
                Option.get
                  (Option.bind (drop "activity " r) (cut ", of system "))
              in
              d := { !d with subject = Activity (a, s, c.line) }
          | "emphasis", "", kids ->
              d := { !d with emphasis = List.concat_map (emphasis sink) kids }
          | "style", "", kids when kids <> [] ->
              d :=
                {
                  !d with
                  styles =
                    List.concat_map
                      (fun (s : Source.node) ->
                        leaf sink s;
                        List.map (fun w -> (w, s.line)) (split ", " s.text))
                      kids;
                }
          | "guides", "", kids ->
              let no_guide =
                List.filter_map
                  (fun (g : Source.node) ->
                    leaf sink g;
                    match key g.text with
                    | Some (p, r)
                      when property p <> None
                           && (r = "none" || drop "none, " r <> None) ->
                        property p
                    | _ ->
                        unread sink g "as a guide";
                        None)
                  kids
              in
              d := { !d with no_guide }
          | "view state", "", kids ->
              d := { !d with states = each state_decl kids }
          | "side by side", "", kids ->
              let parts =
                List.filter_map
                  (fun (p : Source.node) ->
                    match key p.text with
                    | Some (k, v) when v <> "" ->
                        Some (k, v, arguments sink p.children, p.line)
                    | _ ->
                        unread sink p "as \"NAME: VISUALIZATION\"";
                        None)
                  kids
              in
              d := { !d with parts }
          | "shared", "", kids ->
              let shared =
                List.filter_map
                  (fun (s : Source.node) ->
                    leaf sink s;
                    match
                      Option.bind
                        (drop "colour shows " s.text)
                        (cut ", the same in ")
                    with
                    | Some (f, parts) -> Some (f, split " and " parts, s.line)
                    | None ->
                        unread sink s "as something shared";
                        None)
                  kids
              in
              d := { !d with shared }
          | "expect", "", kids ->
              List.iter
                (fun (x : Source.node) ->
                  match key x.text with
                  | Some (k, "") when k = "at first" || drop "when " k <> None
                    ->
                      List.iter (leaf sink) x.children
                  | _ -> leaf sink x)
                kids;
              d := { !d with expect = kids }
          | "refused", "", kids -> d := { !d with refused = each refused kids }
          | _ -> (
              match drop "added to " k with
              | Some part when rest = "" ->
                  let pressed, drawn =
                    List.partition
                      (fun (x : Source.node) -> drop "when " x.text <> None)
                      c.children
                  in
                  let a =
                    {
                      part;
                      at = c.line;
                      elements = List.filter_map (fun x -> element sink x) drawn;
                      responses = each response pressed;
                    }
                  in
                  d := { !d with additions = !d.additions @ [ a ] }
              | _ -> unread sink c "here"))
      | None when made -> unread sink c "in a visualization made from another"
      | None ->
          d :=
            { !d with elements = !d.elements @ Option.to_list (element sink c) })
    n.children;
  let d = !d in
  named_twice sink "parameters"
    (List.map (fun (k, _, l) -> (k, l)) d.parameters);
  named_twice sink "view states"
    (List.map (fun (s : state_decl) -> (s.state, s.state_at)) d.states);
  named_twice sink "wishes of style" d.styles;
  named_twice sink "parts" (List.map (fun (k, _, _, l) -> (k, l)) d.parts);
  (* Taken from the text, so that a view state that could not be read is not
     said to be missing as well. *)
  let states =
    List.concat_map
      (fun (x : Source.node) ->
        if x.text = "view state:" then
          List.filter_map
            (fun (s : Source.node) -> Option.map fst (key s.text))
            x.children
        else [])
      n.children
  in
  List.iter
    (fun (s : step) ->
      List.iteri
        (fun i (k, v, line) ->
          if
            List.exists
              (fun (x, _, _) -> x = k)
              (List.filteri (fun j _ -> j < i) s.given)
          then problem sink line "The step \"%s\" gives \"%s\" twice." s.step k;
          if (not (List.mem k states)) && quoted v = None then
            problem sink line
              "There is no view state \"%s\", and a value of the step's own is \
               in quotes."
              k)
        s.given)
    d.steps;
  d
