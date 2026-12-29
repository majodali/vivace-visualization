(** What a reader is to be able to do, and whether the marks let them. A task is
    read in a few exact forms. Each is looked for in every view that can be
    reached. *)

open Model
open Scene

type task =
  | Follow of string * string * string
      (** [follow repairs of one kind over quarter] *)
  | Compare of bool * string * string * string option
      (** [compare (the share of) repairs between kinds in one quarter] *)
  | Read of string * string * (bool * string) option
      (** [read repairs of each kind in any quarter]; [true] for any *)
  | In_order  (** [follow the steps in order] *)
  | Tell of string * string  (** [tell who acts in each step] *)
  | Dealing  (** [tell which participants have a step between them] *)

let of_marks =
  [
    "follow M of one S over T";
    "compare M between Ss";
    "compare the share of M between Ss";
    "read M of each S";
    "follow the steps in order";
    "tell F in each THING";
    "tell which participants have a step between them";
  ]

let of_a_form =
  [
    "choose a NAME";
    "tell how the ASKING ended";
    "an operation in its own words";
  ]

let unchecked forms = function
  | [] -> []
  | l ->
      [
        Printf.sprintf "What a reader can do is not checked here: %s.%s"
          (Words.list (List.map (fun s -> "\"" ^ s ^ "\"") l))
          (if forms = [] then ""
           else
             " This version checks: "
             ^ Words.list (List.map (fun s -> "\"" ^ s ^ "\"") forms)
             ^ ".");
      ]

(** [quarter] of [kinds in one quarter], and whether it is any quarter. *)
let during s =
  let rec go = function
    | [] -> (s, None)
    | (sep, any) :: r -> (
        match Words.cut sep s with
        | Some (a, t) -> (a, Some (any, t))
        | None -> go r)
  in
  go
    [
      (" in one ", false);
      (" at one ", false);
      (" in the ", false);
      (" at the ", false);
      (" in any ", true);
      (" at any ", true);
      (" in each ", true);
      (" at each ", true);
    ]

let read s =
  let bare = Words.without_article in
  match s with
  | "follow the steps in order" -> Some In_order
  | "tell which participants have a step between them" -> Some Dealing
  | _ -> (
      match
        ( Option.bind (Words.drop "follow " s) (Words.cut " of one "),
          Option.bind (Words.drop "compare " s) (Words.cut " between "),
          Option.bind (Words.drop "read " s) (Words.cut " of each "),
          Words.drop "tell " s )
      with
      | Some (m, rest), _, _, _ ->
          Option.map
            (fun (f, t) -> Follow (bare m, f, bare t))
            (Words.cut " over " rest)
      | _, Some (m, rest), _, _ -> (
          let f, t = during rest in
          match (Words.drop "the share of " m, t) with
          | _, Some (true, _) -> None
          | Some m, t -> Some (Compare (true, bare m, f, Option.map snd t))
          | None, t -> Some (Compare (false, bare m, f, Option.map snd t)))
      | _, _, Some (m, rest), _ ->
          let f, t = during rest in
          Some (Read (bare m, f, t))
      | _, _, _, Some rest -> (
          match (Words.cut " in each " rest, Words.cut " of each " rest) with
          | Some (f, thing), _ | None, Some (f, thing) ->
              Some (Tell (bare f, thing))
          | None, None -> None)
      | _ -> None)

let names = function
  | Follow (m, s, t) -> [ m; s; t ]
  | Compare (_, m, s, t) -> m :: s :: Option.to_list t
  | Read (m, s, t) -> m :: s :: Option.to_list (Option.map snd t)
  | In_order | Tell _ | Dealing -> []

(** A name among those there are, also from its plural. *)
let among known n =
  [
    Some n;
    Words.drop_end "s" n;
    Words.drop_end "es" n;
    Option.map (fun x -> x ^ "y") (Words.drop_end "ies" n);
  ]
  |> List.filter_map Fun.id
  |> List.find_opt (fun x -> List.mem x known)

type service = Well | Poorly of string | Not of string

let better a b =
  match (a, b) with
  | Well, _ | _, Well -> Well
  | (Poorly _ as x), _ | _, (Poorly _ as x) -> x
  | x, _ -> x

(** The best that any view and part of it does, or [none]. *)
let best none f (views : part list list) =
  match List.concat_map (List.map f) views with
  | [] -> none
  | x :: r -> List.fold_left better x r

let has property field m =
  List.exists (fun (p, f, _) -> p = property && f = field) m.shows

let all_of m = every (fun _ -> true) [ m ]
let tells field m = List.mem field m.tells

(** Whether what a mark tells is for one value of a field. *)
let within t (m : mark) =
  match t with
  | None -> true
  | Some (t : field) -> List.mem_assoc t.name m.fixed

(** The words of a field that there are records of. *)
let present (t : table) (f : field) =
  List.filter
    (fun w -> List.exists (fun r -> get r f.name = Some (Word w)) t.records)
    f.words

let for_each (p : part) (s : field) is =
  let marks = every is p.marks in
  let l = present p.table s in
  l <> []
  && List.for_all
       (fun w -> List.exists (fun m -> m.key = Some (s.name, Word w)) marks)
       l

(** Whether a reader can know which [s] each mark of a shape is for. *)
let known (p : part) (s : field) shape =
  let by_colour =
    List.exists (fun m -> has Colour s.name m) (of_shape shape p.marks)
    && List.exists
         (fun g -> g.property = Colour && g.field = s.name && g.by <> Left_out)
         p.guides
  in
  let named m =
    List.exists (fun c -> c.shape = Text && tells s.name c) (all_of m)
  in
  by_colour
  || for_each p s (fun m -> m.shape = shape && named m)
  || (shape = Tick && for_each p s (fun m -> m.shape = Note && named m))

let unnamed (s : field) shape =
  Not
    (Printf.sprintf "nothing says which %s a %s is for" s.name
       (shape_name shape))

let left_out (p : part) property (f : field) =
  List.exists
    (fun g -> g.property = property && g.field = f.name && g.by = Left_out)
    p.guides

(** Points that show [m] by their height, for every [s] along the way across. *)
let along (p : part) (m : field) (s : field) t =
  let words = present p.table s in
  let points =
    every
      (fun x ->
        x.shape = Point && has Across s.name x && has Up m.name x && within t x)
      p.marks
  in
  words <> []
  && List.for_all
       (fun w ->
         List.exists
           (fun (x : mark) -> List.assoc_opt s.name x.fixed = Some (Word w))
           points)
       words

let follow (m : field) (s : field) (t : field) views =
  let through (p : part) =
    let line l =
      l.shape = Line
      && List.exists
           (fun c -> c.shape = Point && has Across t.name c && has Up m.name c)
           l.children
    in
    if not (for_each p s line) then Not ""
    else if left_out p Across t then
      Not (Printf.sprintf "nothing says which %s a point is for" t.name)
    else if known p s Line then Well
    else unnamed s Line
  in
  let anywhere =
    List.exists
      (List.exists (fun p ->
           for_each p s (fun x -> tells m.name x && within (Some t) x)))
      views
  in
  match best (Not "") through views with
  | Not "" when anywhere ->
      Poorly
        (Printf.sprintf "no line goes through it, so one %s is seen at a time"
           t.name)
  | Not "" ->
      Not
        (Printf.sprintf
           "no line for each %s goes through points with %s across and %s up"
           s.name t.name m.name)
  | x -> x

let compare_ share (m : field) (s : field) (t : field option) views =
  let on (p : part) =
    let line l =
      l.shape = Line
      && List.exists
           (fun c -> c.shape = Point && has Up m.name c && within t c)
           l.children
    in
    let bar b = b.shape = Bar && has Length m.name b && within t b in
    let tick k = k.shape = Tick && tells m.name k && within t k in
    let named shape = if known p s shape then Well else unnamed s shape in
    if for_each p s tick then named Tick
    else if share then Not ""
    else if for_each p s line then named Line
    else if for_each p s bar then named Bar
    else if along p m s t then
      if left_out p Across s then
        Not (Printf.sprintf "nothing says which %s a point is for" s.name)
      else Well
    else if
      for_each p s (fun x -> x.shape = Text && tells m.name x && within t x)
    then
      Poorly
        (Printf.sprintf "%s is only written, to be compared in one's head"
           m.name)
    else if for_each p s (fun x -> tells m.name x && within t x) then
      Poorly (Printf.sprintf "%s is shown by neither place nor length" m.name)
    else Not ""
  in
  match best (Not "") on views with
  | Not "" when share ->
      Not
        (Printf.sprintf
           "nothing shows %s as part of a whole, which this version finds only \
            in a ring of ticks"
           m.name)
  | Not "" ->
      Not
        (Printf.sprintf "nothing shows %s for each %s%s" m.name s.name
           (match t with Some t -> " in one " ^ t.name | None -> ""))
  | x -> x

let read_off (m : field) (s : field) t views =
  let any, t =
    match t with Some (a, t) -> (a, Some t) | None -> (false, None)
  in
  let said w is =
    let here (x : mark) =
      is x
      &&
      match (t, w) with
      | Some (t : field), Some w ->
          List.assoc_opt t.name x.fixed = Some (Word w)
      | _ -> within t x
    in
    List.exists (List.exists (fun p -> for_each p s here)) views
  in
  let text x = x.shape = Text && tells m.name x in
  let scaled =
    List.exists
      (List.exists (fun (p : part) ->
           List.exists
             (fun g ->
               (g.property = Up || g.property = Length)
               && g.field = m.name && g.by = Drawn)
             p.guides))
      views
  in
  let on_scale x = scaled && (has Up m.name x || has Length m.name x) in
  let wanted =
    match (any, t, views) with
    | true, Some t, (p :: _) :: _ ->
        List.map (fun w -> Some w) (present p.table t)
    | _ -> [ None ]
  in
  (* With no time named, a text that is for one of several is for that only. *)
  let one_of_many =
    if t <> None then None
    else
      List.concat_map
        (List.concat_map (fun (p : part) ->
             every text p.marks
             |> List.concat_map (fun (x : mark) ->
                 List.filter_map
                   (fun (f, v) ->
                     match (field_of p.table f, v) with
                     | Some g, Word w
                       when f <> s.name
                            && List.length (present p.table g) > 1
                            && List.exists
                                 (fun r ->
                                   List.exists
                                     (fun q ->
                                       get q s.name = get r s.name
                                       && get q f <> get r f)
                                     p.table.records)
                                 p.table.records ->
                         Some (f, w)
                     | _ -> None)
                   x.fixed)))
        views
      |> function
      | [] -> None
      | x :: _ -> Some x
  in
  match List.filter (fun w -> not (said w text)) wanted with
  | [] -> (
      match one_of_many with
      | Some (f, _) ->
          Poorly (Printf.sprintf "it is written for one %s at a time" f)
      | None -> Well)
  | missing when List.for_all (fun w -> said w on_scale) missing ->
      Poorly (Printf.sprintf "%s is only read off a scale" m.name)
  | missing ->
      Not
        (Printf.sprintf "no text says %s for each %s%s" m.name s.name
           (match (List.filter_map Fun.id missing, t) with
           | [], Some t -> " in one " ^ t.name
           | [], None -> ""
           | l, _ -> " in " ^ Words.list l))

(* ---- Things of a subject in another model ---- *)

let things (p : part) thing =
  Option.map (fun (t : table) -> t) (List.assoc_opt thing p.table.things)

(** The marks for one thing. *)
let marks_for (p : part) thing r =
  every
    (fun m ->
      (match m.key with Some (k, _) -> k = thing | None -> false)
      && m.record = r)
    p.marks

let named_places (p : part) shape =
  let l = of_shape shape p.marks in
  l <> []
  && List.for_all
       (fun m ->
         List.exists (fun c -> c.shape = Text && tells "name" c) m.children)
       l

let steps_in_order stepped views =
  let on (p : part) =
    match things p "step" with
    | None -> if stepped then Well else Not "there are no steps here"
    | Some t ->
        let order = "order of the steps" in
        let every_step is =
          List.for_all
            (fun r -> List.exists is (marks_for p "step" r))
            t.records
        in
        if every_step (has Down order) then Well
        else if every_step (fun m -> List.exists (tells order) (all_of m)) then
          Poorly "their order is only written as a number"
        else Not "nothing shows the order of the steps"
  in
  best (Not "nothing is drawn") on views

let tell f thing views =
  let on (p : part) =
    match things p thing with
    | None -> Not (Printf.sprintf "there is no %s here" thing)
    | Some t when field_of t f = None ->
        Not
          (Printf.sprintf "a %s has no \"%s\". It has: %s" thing f
             (Words.list (List.map (fun (f : field) -> f.name) t.fields)))
    | Some t ->
        let one r =
          let marks = List.concat_map all_of (marks_for p thing r) in
          let telling = List.filter (tells f) marks in
          let left_out m =
            List.exists
              (fun (q, g, _) ->
                g = f
                && List.exists
                     (fun g -> g.property = q && g.field = f && g.by = Left_out)
                     p.guides)
              m.shows
          in
          if List.exists (fun m -> m.shape = Text) telling then Well
          else if
            List.exists
              (fun m ->
                m.shape = Arrow && m.ends <> None
                && not (List.exists (fun (_, g, _) -> g = f) m.shows))
              telling
          then
            if named_places p Column then Well
            else Not "the columns do not say whose they are"
          else if List.exists left_out telling then
            Not (Printf.sprintf "nothing says what stands for which %s" f)
          else if List.exists (has Thickness f) telling then
            Poorly "it is only shown by thickness"
          else if telling <> [] then Well
          else Not ""
        in
        let with_it = List.filter (fun r -> get r f <> None) t.records in
        let results = List.map (fun r -> (r, one r)) with_it in
        if with_it = [] then Not (Printf.sprintf "no %s has one" thing)
        else
          let missing = List.filter (fun (_, s) -> s = Not "") results in
          if List.length missing = List.length results then
            Not "nothing shows it"
          else if missing <> [] then
            Not
              (Printf.sprintf "nothing shows it for %d of the %d"
                 (List.length missing) (List.length results))
          else
            List.fold_left
              (fun a (_, s) ->
                match (a, s) with
                | Not _, _ -> a
                | _, Not _ -> s
                | Poorly _, _ -> a
                | _ -> s)
              Well results
  in
  best (Not "nothing is drawn") on views

let dealing views =
  let on (p : part) =
    match (things p "pair", things p "step") with
    | Some pairs, Some steps ->
        let drawn thing shape (t : table) =
          t.records <> []
          && List.for_all
               (fun r ->
                 List.exists
                   (fun m -> m.shape = shape && m.ends <> None)
                   (marks_for p thing r))
               t.records
        in
        if drawn "pair" Line pairs then
          if named_places p Box then Well
          else Not "the boxes do not say whose they are"
        else if drawn "step" Arrow steps then
          if named_places p Column then
            Poorly "it is to be gathered from the arrows, one by one"
          else Not "the columns do not say whose they are"
        else Not "nothing joins them"
    | _ -> Not "there are no participants here"
  in
  best (Not "nothing is drawn") on views

(** Whether the views serve a task. [own] are the names there are besides the
    fields of the subject. *)
let served ~stepped (t : table) own views task =
  let known =
    List.map fst own @ List.map (fun (f : field) -> f.name) t.fields
  in
  let field ~number n k =
    match among known n with
    | None ->
        Not
          (Printf.sprintf "there is no \"%s\" here. There is: %s" n
             (Words.list known))
    | Some x -> (
        let f =
          match List.assoc_opt x own with
          | Some f -> f
          | None -> Option.get (field_of t x)
        in
        match (number, f.number) with
        | true, false -> Not ("it takes a number, and " ^ describe f)
        | false, true -> Not ("it takes a field of words, and " ^ describe f)
        | _ -> k f)
  in
  let words = field ~number:false and amount = field ~number:true in
  let maybe t k =
    match t with None -> k None | Some t -> words t (fun f -> k (Some f))
  in
  match task with
  | Follow (m, s, over) ->
      amount m (fun m ->
          words s (fun s -> words over (fun over -> follow m s over views)))
  | Compare (share, m, s, during) ->
      amount m (fun m ->
          words s (fun s -> maybe during (fun t -> compare_ share m s t views)))
  | Read (m, s, during) ->
      amount m (fun m ->
          words s (fun s ->
              maybe (Option.map snd during) (fun t ->
                  read_off m s
                    (Option.map (fun t -> (fst (Option.get during), t)) t)
                    views)))
  | In_order -> steps_in_order stepped views
  | Tell (f, thing) -> tell f thing views
  | Dealing -> dealing views
