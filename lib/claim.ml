(** What a message claims of the subject, in a few exact forms, and whether it
    is so. *)

open Model

type amount =
  | Words_for of string * float * float  (** [half]: exactly 1 of 2 *)
  | Percent of string * float * int
      (** [38%], and how many digits are written after the point *)

type claim =
  | Passes of string * string * string  (** [in Q3, cargo passes city] *)
  | Share of string option * string * amount * string
      (** [in Q4, cargo is 38% of the repairs] *)
  | Extreme of string option * string * string * string
      (** [in Q4, cargo has the most repairs] *)
  | Than of string option * string * string * string * string
      (** [in Q4, cargo has more repairs than road] *)
  | Every of string * bool * string
      (** [cargo rises in every quarter]; [true] for rises *)
  | From_to of string * bool * (string * float) * (string * float) * string
      (** [cargo rises from 12 to 41 repairs] *)
  | Shares_from_to of string * bool * amount * amount * string
      (** [cargo rises from 15% to 38% of the repairs] *)

let forms =
  [
    "in WHEN, A passes B";
    "A is half of the F";
    "A is 38% of the F";
    "A has the most F";
    "A has more F than B";
    "A rises in every WHEN";
    "A rises from 12 to 41 F";
    "A rises from 15% to 38% of the F";
  ]

(* ---- Reading ---- *)

let percent s =
  Option.bind (Words.drop_end "%" s) (fun n ->
      if String.exists (fun c -> c = ' ' || c = '-' || c = '+') n then None
      else
        Option.map
          (fun x ->
            let digits =
              match String.index_opt n '.' with
              | Some i -> String.length n - i - 1
              | None -> 0
            in
            Percent (s, x, digits))
          (Words.number n))

let in_words =
  [
    ("half", 1., 2.);
    ("a third", 1., 3.);
    ("two thirds", 2., 3.);
    ("a quarter", 1., 4.);
    ("three quarters", 3., 4.);
    ("a fifth", 1., 5.);
    ("a tenth", 1., 10.);
  ]

let amount s =
  match List.find_opt (fun (x, _, _) -> x = s) in_words with
  | Some (x, part, whole) -> Some (Words_for (x, part, whole))
  | None -> percent s

let first_of l = List.find_map (fun f -> f ()) l

let number_field (t : table) f =
  List.find_opt (fun (g : field) -> g.name = f && g.number) t.fields

(** [None] when the message is of no form this version checks. *)
let read (t : table) m : claim option =
  let time, rest =
    match Option.bind (Words.drop "in " m) (Words.cut ", ") with
    | Some (w, rest) -> (Some w, rest)
    | None -> (None, m)
  in
  let between sep make = Option.bind (Words.cut sep rest) make in
  let moves up word =
    if time <> None then None
    else
      first_of
        [
          (fun () ->
            between
              (" " ^ word ^ " in every ")
              (fun (a, w) -> Some (Every (a, up, w))));
          (fun () ->
            between
              (" " ^ word ^ " from ")
              (fun (a, r) ->
                Option.bind (Words.cut " to " r) (fun (x, r) ->
                    match (percent x, Words.cut " of the " r) with
                    | Some p, Some (y, f) ->
                        Option.map
                          (fun q -> Shares_from_to (a, up, p, q, f))
                          (percent y)
                    | _ -> (
                        match (Words.number x, Words.cut " " r) with
                        | Some n, Some (y, f) ->
                            Option.map
                              (fun k -> From_to (a, up, (x, n), (y, k), f))
                              (Words.number y)
                        | _ -> None))));
        ]
  in
  let extreme word =
    between
      (" has the " ^ word ^ " ")
      (fun (a, f) -> Some (Extreme (time, a, word, f)))
  in
  let than word =
    between
      (" has " ^ word ^ " ")
      (fun (a, r) ->
        Option.map
          (fun (f, b) -> Than (time, a, word, f, b))
          (Words.cut " than " r))
  in
  first_of
    [
      (fun () ->
        between " is " (fun (a, r) ->
            Option.bind (Words.cut " of the " r) (fun (s, f) ->
                match amount s with
                (* "is half of the battle" may be a figure of speech *)
                | Some (Words_for _) when number_field t f = None -> None
                | Some s -> Some (Share (time, a, s, f))
                | None -> None)));
      (fun () ->
        Option.bind time (fun w ->
            between " passes " (fun (a, b) -> Some (Passes (w, a, b)))));
      (fun () -> moves true "rises");
      (fun () -> moves false "falls");
      (fun () -> extreme "most");
      (fun () -> extreme "fewest");
      (fun () -> extreme "least");
      (fun () -> than "more");
      (fun () -> than "fewer");
      (fun () -> than "less");
    ]

(** What a message is about, and what it is compared with. *)
let about = function
  | Passes (_, a, b) | Than (_, a, _, _, b) -> (a, Some b)
  | Share (_, a, _, _)
  | Extreme (_, a, _, _)
  | Every (a, _, _)
  | From_to (a, _, _, _, _)
  | Shares_from_to (a, _, _, _, _) ->
      (a, None)

(* ---- Checking ---- *)

exception Not_so of string

let no fmt = Printf.ksprintf (fun s -> raise (Not_so s)) fmt
let names l = Words.list (List.map (fun (f : field) -> f.name) l)
let number x = show (Number x)

(** The one field that has a word among its values. *)
let field_with (t : table) a =
  match List.filter (fun (g : field) -> List.mem a g.words) t.fields with
  | [ g ] -> g
  | [] -> no "there is no \"%s\" in the subject" a
  | l -> no "\"%s\" could be any of these: %s" a (names l)

let numbers (t : table) = List.filter (fun (f : field) -> f.number) t.fields

let measure (t : table) f =
  match (number_field t f, numbers t) with
  | Some f, _ -> f
  | None, [] -> no "the subject has no numbers, and so no \"%s\"" f
  | None, l -> no "the subject has no number \"%s\". It has: %s" f (names l)

let only_measure (t : table) =
  match numbers t with
  | [ f ] -> f
  | [] -> no "the subject has no numbers"
  | l -> no "it does not say of which of these: %s" (names l)

let is (f : field) w r = get r f.name = Some (Word w)

(** The records at a time, or all of them, and how to say when. *)
let at (t : table) time (g : field) =
  match time with
  | None -> (t.records, "")
  | Some w ->
      let f = field_with t w in
      if f.name = g.name then no "%s and what it is about are both %s" w g.name
      else (List.filter (is f w) t.records, " in " ^ w)

(** The one number for a thing. *)
let value (t : table) (f : field) (g : field) a (records, whens) =
  match List.filter (is g a) records with
  | [ r ] -> (
      match get r f.name with
      | Some (Number n) -> n
      | _ -> no "%s is not given for %s%s" f.name a whens)
  | [] -> no "%s is not given for %s%s" f.name a whens
  | l ->
      let differ =
        List.find_opt
          (fun (h : field) ->
            h.name <> g.name && h.words <> []
            && List.exists (fun r -> get r h.name <> get (List.hd l) h.name) l)
          t.fields
      in
      no "%s has %d values of %s%s. Say which%s" a (List.length l) f.name whens
        (match (differ, whens) with
        | Some h, "" -> (
            match get (List.hd l) h.name with
            | Some (Word w) -> Printf.sprintf ", as in \"in %s, ...\"" w
            | _ -> "")
        | _ -> "")

let sum (f : field) records =
  List.fold_left
    (fun n r -> match get r f.name with Some (Number x) -> n +. x | _ -> n)
    0. records

let share (f : field) (g : field) a amount (records, whens) =
  if List.exists (is g a) records = false then
    no "%s is not given for %s%s" f.name a whens;
  let some = sum f (List.filter (is g a) records) and all = sum f records in
  let of_all () = Printf.sprintf "%s of %s" (number some) (number all) in
  match amount with
  | Words_for (words, part, whole) ->
      if
        not
          (all > 0.
          && Float.abs ((some *. whole) -. (all *. part)) <= 1e-9 *. all)
      then no "%s is %s %s%s, which is not %s" a (of_all ()) f.name whens words
  | Percent (written, p, digits) ->
      if all <= 0. then
        no "%s is %s %s%s, which is no percentage" a (of_all ()) f.name whens;
      let x = 100. *. some /. all and unit = 10. ** float_of_int digits in
      (* as written: rounded to its digits, a half upwards *)
      if
        Float.abs (Float.floor ((x *. unit) +. 0.5 +. 1e-9) -. (p *. unit))
        > 1e-6
      then
        no "%s is %s %s%s, which is %.*f%% and not %s" a (of_all ()) f.name
          whens (digits + 1) x written

(** The field that things rise and fall along. *)
let along (t : table) (g : field) name =
  let l =
    List.filter
      (fun (f : field) -> f.ordered && f.words <> [] && f.name <> g.name)
      t.fields
  in
  match name with
  | Some n -> (
      match List.find_opt (fun (f : field) -> f.name = n) l with
      | Some f -> f
      | None when l = [] ->
          no "the subject has no \"%s\" with an order to rise or fall along" n
      | None ->
          no "\"%s\" is nothing to rise or fall along. There is: %s" n (names l)
      )
  | None -> (
      match l with
      | [ f ] -> f
      | [] -> no "the subject has nothing with an order to rise or fall along"
      | l -> no "it does not say along which of these: %s" (names l))

let ends (f : field) =
  match (f.words, List.rev f.words) with
  | first :: _ :: _, last :: _ -> (first, last)
  | _ -> no "there is only one %s" f.name

let passes (t : table) w a b =
  let time = field_with t w and g = field_with t a in
  let f = only_measure t in
  if not time.ordered then no "%s has no order to pass along" time.name;
  if (field_with t b).name <> g.name then
    no "%s is a %s, and %s a %s" a g.name b (field_with t b).name;
  if time.name = g.name then no "%s and what it is about are both %s" w g.name;
  let given w =
    let one x =
      match value t f g x (at t (Some w) g) with
      | n -> Some n
      | exception Not_so _ -> None
    in
    match (one a, one b) with
    | Some x, Some y -> (x, y)
    | _ -> no "%s is not given for both in %s" f.name w
  in
  let x, y = given w in
  if x <= y then no "in %s %s is %s and %s is %s" w a (number x) b (number y);
  let rec before = function
    | p :: y :: _ when y = w -> Some p
    | _ :: r -> before r
    | [] -> None
  in
  match before time.words with
  | None -> no "%s is the first %s, so nothing is passed in it" w time.name
  | Some p ->
      let x, y = given p in
      if x > y then no "%s was above %s already in %s" a b p

let holds (t : table) = function
  | Passes (w, a, b) -> passes t w a b
  | Share (time, a, amount, f) ->
      let f = measure t f and g = field_with t a in
      share f g a amount (at t time g)
  | Extreme (time, a, word, f) -> (
      let f = measure t f and g = field_with t a in
      let scope = at t time g in
      let mine = value t f g a scope in
      let beats x = if word = "most" then x > mine else x < mine in
      let others =
        List.filter (fun w -> w <> a) g.words
        |> List.map (fun w -> (w, value t f g w scope))
      in
      match
        ( List.find_opt (fun (_, x) -> beats x) others,
          List.find_opt (fun (_, x) -> x = mine) others )
      with
      | Some (w, x), _ ->
          no "%s has %s%s and %s has %s" a (number mine) (snd scope) w
            (number x)
      | None, Some (w, _) ->
          no "%s and %s both have %s%s" a w (number mine) (snd scope)
      | None, None -> if others = [] then no "there is only one %s" g.name)
  | Than (time, a, word, f, b) ->
      let f = measure t f and g = field_with t a in
      if (field_with t b).name <> g.name then
        no "%s is a %s, and %s a %s" a g.name b (field_with t b).name;
      let scope = at t time g in
      let x = value t f g a scope and y = value t f g b scope in
      if not (if word = "more" then x > y else x < y) then
        no "%s has %s%s and %s has %s" a (number x) (snd scope) b (number y)
  | Every (a, up, name) ->
      let g = field_with t a in
      let time = along t g (Some name) and f = only_measure t in
      ignore (ends time);
      let rec go = function
        | (v, x) :: ((w, y) :: _ as r) ->
            if not (if up then y > x else y < x) then
              no "%s is %s in %s and %s in %s" a (number x) v (number y) w;
            go r
        | _ -> ()
      in
      go (List.map (fun w -> (w, value t f g a (at t (Some w) g))) time.words)
  | From_to (a, up, (_, x), (_, y), f) ->
      let f = measure t f and g = field_with t a in
      let first, last = ends (along t g None) in
      let p = value t f g a (at t (Some first) g)
      and q = value t f g a (at t (Some last) g) in
      if p <> x || q <> y then
        no "%s is %s in %s and %s in %s" a (number p) first (number q) last;
      if not (if up then y > x else y < x) then
        no "from %s to %s is no %s" (number x) (number y)
          (if up then "rise" else "fall")
  | Shares_from_to (a, up, x, y, f) -> (
      let f = measure t f and g = field_with t a in
      let first, last = ends (along t g None) in
      share f g a x (at t (Some first) g);
      share f g a y (at t (Some last) g);
      match (x, y) with
      | Percent (p, x, _), Percent (q, y, _)
        when not (if up then y > x else y < x) ->
          no "from %s to %s is no %s" p q (if up then "rise" else "fall")
      | _ -> ())

(** Whether a message holds. [None] when it is of no form this version checks.
*)
let check (t : table) m : (unit, string) result option =
  Option.map
    (fun c ->
      match holds t c with () -> Ok () | exception Not_so s -> Error s)
    (read t m)
