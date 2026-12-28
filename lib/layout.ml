(** Where the marks of a diagram go. The scene says what there is, and a
    diagram's place is mostly free, so places are looked for that meet what
    [must:] and [should:] ask. What was found is then checked against them
    ([broken]), and not taken on trust. Charts and rows of cells are placed by
    Svg. *)

open Model
open Scene

type rule =
  | Apart of shape  (** [no box overlaps another] *)
  | Around_boxes  (** [no line passes through a box it does not join] *)
  | Uncrossed  (** [lines do not cross] *)
  | Left_of of string * string  (** [users are left of components] *)
  | Short  (** [arrows are short] *)
  | Nearer  (** [boxes joined by thicker lines are nearer] *)

let rule s =
  match s with
  | "no text overlaps another" -> Some (Apart Text)
  | "no box overlaps another" -> Some (Apart Box)
  | "no note overlaps another" -> Some (Apart Model.Note)
  | "no line passes through a box it does not join" -> Some Around_boxes
  | "lines do not cross" -> Some Uncrossed
  | "arrows are short" -> Some Short
  | "boxes joined by thicker lines are nearer" -> Some Nearer
  | _ -> (
      match Words.cut " are left of " s with
      | Some (a, b) -> (
          match (Words.drop_end "s" a, Words.drop_end "s" b) with
          | Some a, Some b -> Some (Left_of (a, b))
          | _ -> None)
      | None -> None)

(** A matter of more and less, which can be wanted and not required. *)
let by_degree = function
  | Short | Nearer -> true
  | Apart _ | Around_boxes | Uncrossed | Left_of _ -> false

type rules = { must : rule list; should : rule list }
type rect = { x : float; y : float; w : float; h : float }
type anchor = Start | Middle

type text = {
  at : rect;
  lines : string list;
  bold : bool;
  size : int;
  anchor : anchor;
}

type item =
  | Block of rect * bool  (** a box, and whether it is rounded *)
  | Life of float * float * float  (** the line beneath a column's top *)
  | Goes of float * float * float  (** an arrow: from, to, and how far down *)
  | Joining of (float * float) * (float * float) * float
  | Note of rect  (** what stands behind a text beneath an arrow *)
  | Around of rect * rect  (** a frame, and the tab in its corner *)

type t = {
  width : float;
  height : float;
  items : item list;
  texts : text list;
  boxes : (string * rect) list;
  joins : (string * string * float * (float * float) * (float * float)) list;
      (** what a line joins, how many it stands for, and its two ends *)
  columns : (string * string) list;  (** name and sort, from the left *)
  crossed : int;  (** columns passed over by arrows, in all *)
}

exception Cannot of string
(** What this version cannot place, in words. *)

let is_diagram (p : part) =
  List.exists
    (fun m ->
      match m.shape with
      | Column | Arrow | Frame | Box -> true
      | _ -> m.ends <> None)
    p.marks

(* ---- Text ---- *)

let letters s =
  String.fold_left
    (fun k c -> if Char.code c land 0xC0 = 0x80 then k else k + 1)
    0 s

(** A width no less than the text's own in the fonts asked for. It is a guess,
    on the wide side: nothing here can measure a font. *)
let wide ?(bold = false) size s =
  float_of_int (letters s * size) *. if bold then 0.68 else 0.58

let line_height = 16.

(** The words of a text in lines no wider than [room], where words allow it. *)
let wrap ?bold size room s =
  let rec go line = function
    | [] -> [ line ]
    | w :: r ->
        let longer = if line = "" then w else line ^ " " ^ w in
        if line = "" || wide ?bold size longer <= room then go longer r
        else line :: go w r
  in
  go "" (List.filter (( <> ) "") (String.split_on_char ' ' s))

let text ?(bold = false) ?(size = 13) ?(anchor = Middle) x top lines =
  let w =
    List.fold_left (fun a l -> Float.max a (wide ~bold size l)) 0. lines
  in
  {
    at =
      {
        x = (match anchor with Middle -> x -. (w /. 2.) | Start -> x);
        y = top;
        w;
        h = line_height *. float_of_int (List.length lines);
      };
    lines;
    bold;
    size;
    anchor;
  }

(* ---- Geometry ---- *)

let overlap a b =
  a.x < b.x +. b.w && b.x < a.x +. a.w && a.y < b.y +. b.h && b.y < a.y +. a.h

let turn (ax, ay) (bx, by) (cx, cy) =
  compare (((bx -. ax) *. (cy -. ay)) -. ((by -. ay) *. (cx -. ax))) 0.

(** Whether two lines cross, or one touches the other with its end. *)
let cross (a, b) (c, d) =
  let on (px, py) (qx, qy) (rx, ry) =
    Float.min px qx <= rx
    && rx <= Float.max px qx
    && Float.min py qy <= ry
    && ry <= Float.max py qy
  in
  let t1 = turn a b c
  and t2 = turn a b d
  and t3 = turn c d a
  and t4 = turn c d b in
  (t1 <> t2 && t3 <> t4)
  || (t1 = 0 && on a b c)
  || (t2 = 0 && on a b d)
  || (t3 = 0 && on c d a)
  || (t4 = 0 && on c d b)

let centre r = (r.x +. (r.w /. 2.), r.y +. (r.h /. 2.))

(** Whether a line enters a box, or passes within [room] of it. *)
let enters ?(room = 0.) (p, q) r =
  let l = r.x -. room and t = r.y -. room in
  let rt = r.x +. r.w +. room and b = r.y +. r.h +. room in
  let apart =
    Float.max (fst p) (fst q) < l
    || Float.min (fst p) (fst q) > rt
    || Float.max (snd p) (snd q) < t
    || Float.min (snd p) (snd q) > b
  in
  let inside (x, y) = l <= x && x <= rt && t <= y && y <= b in
  (not apart)
  && (inside p || inside q
     || List.exists
          (cross (p, q))
          [
            ((l, t), (rt, t));
            ((rt, t), (rt, b));
            ((rt, b), (l, b));
            ((l, b), (l, t));
          ])

let length ((ax, ay), (bx, by)) = Float.hypot (bx -. ax) (by -. ay)

(** Every two of a list. *)
let rec twos = function
  | [] -> []
  | x :: r -> List.map (fun y -> (x, y)) r @ twos r

(* ---- Looking for places ---- *)

(** What breaking a rule costs, by whether it is required, wanted, or not asked.
    What is not asked still settles between places otherwise alike. *)
let weigh rules r =
  if List.mem r rules.must then 1e6
  else if List.mem r rules.should then 1e3
  else 1.

(** The best to be reached from [start], by the best single change each time. *)
let rec improve cost changes (best, c) =
  let better =
    List.fold_left
      (fun (b, bc) x ->
        let xc = cost x in
        if xc < bc -. 1e-9 then (x, xc) else (b, bc))
      (best, c) (changes best)
  in
  if snd better < c then improve cost changes better else (best, c)

let search cost changes starts =
  match
    List.map (fun s -> improve cost changes (s, cost s)) starts
    |> List.stable_sort (fun (_, a) (_, b) -> compare a b)
  with
  | (x, _) :: _ -> x
  | [] -> raise (Cannot "a diagram of nothing")

let place l x =
  let rec go i = function
    | [] -> raise Not_found
    | y :: _ when y = x -> i
    | _ :: r -> go (i + 1) r
  in
  go 0 l

let word f m = match get m.record f with Some (Word w) -> w | _ -> ""
let number f m = match get m.record f with Some (Number n) -> n | _ -> 0.

let level p m =
  List.find_map (fun (q, _, v) -> if q = p then Some v else None) m.shows

let inner place m =
  List.filter_map
    (fun c ->
      if c.shape = Text && c.place = Some place then Some c.text else None)
    m.children

let top_texts (p : part) =
  List.filter (fun m -> m.shape = Text && m.place = Some Top) p.marks
  |> List.mapi (fun i m ->
      text ~bold:m.title
        ~size:(if m.title then 18 else 14)
        ~anchor:Start 20.
        (14. +. (24. *. float_of_int i))
        [ m.text ])

(* ---- Columns with arrows between them ---- *)

let sort_of m = word "sort" m

(** How many pairs of columns stand the wrong way round for a rule. *)
let misplaced columns a b =
  let sorts = List.map snd columns in
  List.concat
    (List.mapi
       (fun i s ->
         if s <> a then [] else List.filteri (fun j t -> j < i && t = b) sorts)
       sorts)
  |> List.length

let order rules columns arrows =
  let all = rules.must @ rules.should in
  let crossed cols =
    let at = place (List.map fst cols) in
    List.fold_left (fun n (a, b) -> n + abs (at a - at b) - 1) 0 arrows
  in
  let cost cols =
    List.fold_left
      (fun c r ->
        match r with
        | Left_of (a, b) ->
            c +. (weigh rules r *. float_of_int (misplaced cols a b))
        | _ -> c)
      (Float.min 10. (weigh rules Short) *. float_of_int (crossed cols))
      all
  in
  let n = List.length columns in
  let swap l i j =
    List.mapi
      (fun k x ->
        if k = i then List.nth l j else if k = j then List.nth l i else x)
      l
  and move l i j =
    let x = List.nth l i in
    let rest = List.filteri (fun k _ -> k <> i) l in
    List.filteri (fun k _ -> k < j) rest
    @ (x :: List.filteri (fun k _ -> k >= j) rest)
  in
  let every = List.init n Fun.id in
  let changes l =
    List.concat_map
      (fun i ->
        List.concat_map
          (fun j -> if i = j then [] else [ swap l i j; move l i j ])
          every)
      every
  in
  let turned k =
    List.filteri (fun i _ -> i >= k) columns
    @ List.filteri (fun i _ -> i < k) columns
  in
  let best = search cost changes (List.map turned every) in
  (best, crossed best)

let sequence rules (p : part) : t =
  let columns = of_shape Column p.marks in
  let arrows =
    of_shape Arrow p.marks
    |> List.map (fun m ->
        match (m.ends, level Down m) with
        | Some (a, b), Some (Number n) ->
            if a = b then
              raise
                (Cannot
                   (Printf.sprintf "an arrow from %s to itself, \"%s\"" a
                      (word "words" m)));
            (n, a, b, m)
        | _ -> raise (Cannot "an arrow without its ends and its place"))
    |> List.stable_sort (fun (n, _, _, _) (k, _, _, _) -> compare n k)
  in
  let frames =
    of_shape Frame p.marks
    |> List.map (fun m -> (number "@first" m, number "@last" m, m))
  in
  let notes =
    List.filter
      (fun m -> m.shape = Text && get m.record "@after" <> None)
      p.marks
  in
  let cols, crossed =
    order rules
      (List.map (fun m -> (word "name" m, sort_of m)) columns)
      (List.map (fun (_, a, b, _) -> (a, b)) arrows)
  in
  let head m = String.concat " " (inner Top m) in
  let head_w =
    List.fold_left
      (fun w m -> Float.max w (wide ~bold:true 13 (head m) +. 28.))
      90. columns
  in
  let pitch = Float.max 210. (head_w +. 24.) in
  let x_of name =
    50. +. (head_w /. 2.)
    +. (pitch *. float_of_int (place (List.map fst cols) name))
  in
  let titles = top_texts p in
  let top = 20. +. (24. *. float_of_int (List.length titles)) in
  let items = ref [] and texts = ref (List.rev titles) in
  let add i = items := i :: !items and say t = texts := t :: !texts in
  let y = ref (top +. 40. +. 14.) in
  let opened = ref [] in
  let room = pitch -. 24. in
  List.iter
    (fun (n, a, b, m) ->
      (* A frame that begins here; the one that ends last is outermost. *)
      List.filter (fun (first, _, _) -> first = n) frames
      |> List.stable_sort (fun (_, x, _) (_, z, _) -> compare z x)
      |> List.iter (fun (_, last, f) ->
          let within =
            List.filter_map
              (fun (k, a, b, _) ->
                if n <= k && k <= last then Some [ a; b ] else None)
              arrows
            |> List.concat |> List.map x_of
          in
          let depth = float_of_int (List.length !opened) in
          let pad = Float.max 12. (44. -. (8. *. depth)) in
          let left = List.fold_left Float.min infinity within in
          let right = List.fold_left Float.max neg_infinity within in
          y := !y +. 6.;
          let label =
            match inner Corner f with
            | [] -> None
            | l ->
                Some
                  (text ~bold:true ~anchor:Start
                     (left -. pad +. 8.)
                     (!y +. 3.)
                     [ String.concat " " l ])
          in
          opened := (last, f, left, right, pad, !y, label) :: !opened;
          Option.iter say label;
          y := !y +. if label = None then 8. else 28.);
      let from = x_of a and into = x_of b in
      let toward = if into > from then 1. else -1. in
      (match inner Along m with
      | [] -> y := !y +. 24.
      | l ->
          let lines = wrap 13 room (String.concat " " l) in
          say (text (from +. (toward *. pitch /. 2.)) !y lines);
          y := !y +. (line_height *. float_of_int (List.length lines)) +. 6.);
      add (Goes (from, into, !y));
      y := !y +. 18.;
      List.iter
        (fun note ->
          if number "@after" note = n then begin
            let lines = wrap 13 (room -. 16.) note.text in
            let t = text (from +. (toward *. pitch /. 2.)) !y lines in
            add
              (Note
                 {
                   x = t.at.x -. 8.;
                   y = t.at.y -. 4.;
                   w = t.at.w +. 16.;
                   h = t.at.h +. 8.;
                 });
            say t;
            y := !y +. t.at.h +. 14.
          end)
        notes;
      let closing, still =
        List.partition (fun (last, _, _, _, _, _, _) -> last = n) !opened
      in
      opened := still;
      List.iter
        (fun (_, f, left, right, pad, y0, label) ->
          (match inner Foot f with
          | [] -> ()
          | l ->
              let lines = wrap 13 room (String.concat " " l) in
              say (text (left +. (pitch /. 2.)) (!y -. 6.) lines);
              y := !y +. (line_height *. float_of_int (List.length lines)));
          let frame =
            {
              x = left -. pad;
              y = y0;
              w = right -. left +. (2. *. pad);
              h = !y -. y0;
            }
          in
          let tab =
            match label with
            | Some t -> { frame with w = t.at.w +. 16.; h = 22. }
            | None -> { frame with w = 0.; h = 0. }
          in
          add (Around ({ frame with w = Float.max frame.w (tab.w +. 8.) }, tab));
          y := !y +. 12.)
        closing)
    arrows;
  let foot = !y +. 6. in
  let heads =
    List.map
      (fun m ->
        let x = x_of (word "name" m) in
        let r = { x = x -. (head_w /. 2.); y = top; w = head_w; h = 40. } in
        say (text ~bold:true x (top +. 12.) [ head m ]);
        ( word "name" m,
          r,
          [
            Life (x, top +. 40., foot);
            Block (r, level Shape m = Some (Word "rounded"));
          ] ))
      columns
  in
  {
    width =
      100. +. head_w +. (pitch *. float_of_int (max 0 (List.length cols - 1)));
    height = foot +. 10.;
    items = List.concat_map (fun (_, _, i) -> i) heads @ List.rev !items;
    texts = List.rev !texts;
    boxes = List.map (fun (n, r, _) -> (n, r)) heads;
    joins = [];
    columns = cols;
    crossed;
  }

(* ---- Boxes with lines between them ---- *)

(** Pairs of lines where the thicker is the longer. *)
let farther joins =
  List.filter
    (fun ((_, _, n, a, b), (_, _, k, c, d)) ->
      let l = length (a, b) and m = length (c, d) in
      (n > k && l > m +. 0.5) || (k > n && m > l +. 0.5))
    (twos joins)

(** Lines that cross, but for two that meet at a box they both join. *)
let crossings joins =
  List.filter
    (fun ((a, b, _, p, q), (c, d, _, r, s)) ->
      a <> c && a <> d && b <> c && b <> d && cross (p, q) (r, s))
    (twos joins)

let through ?room boxes joins =
  List.concat_map
    (fun (a, b, _, p, q) ->
      List.filter_map
        (fun (n, r) ->
          if n <> a && n <> b && enters ?room (p, q) r then Some (a, b, n)
          else None)
        boxes)
    joins

let network rules (p : part) : t =
  let marks = of_shape Box p.marks in
  let name = word "name" in
  let label m = String.concat " " (inner Within m) in
  let w =
    List.fold_left
      (fun w m -> Float.max w (wide ~bold:true 13 (label m) +. 28.))
      90. marks
  in
  let h = 44. in
  let lines =
    of_shape Line p.marks
    |> List.filter_map (fun m ->
        Option.map
          (fun (a, b) ->
            (a, b, match level Thickness m with Some (Number n) -> n | _ -> 1.))
          m.ends)
  in
  let names = List.map name marks in
  let n = List.length names in
  let side = int_of_float (Float.ceil (Float.sqrt (float_of_int n))) + 1 in
  let titles = top_texts p in
  let top = 24. +. (24. *. float_of_int (List.length titles)) in
  let rect (c, r) =
    {
      x = 30. +. (float_of_int c *. (w +. 80.));
      y = top +. (float_of_int r *. (h +. 70.));
      w;
      h;
    }
  in
  let placed at =
    let boxes = List.map2 (fun n c -> (n, rect c)) names at in
    let joins =
      List.map
        (fun (a, b, k) ->
          (a, b, k, centre (List.assoc a boxes), centre (List.assoc b boxes)))
        lines
    in
    (boxes, joins)
  in
  (* The same rules as [broken], counted by index, as this is tried for every
     change. *)
  let joined =
    Array.of_list
      (List.map (fun (a, b, k) -> (place names a, place names b, k)) lines)
  in
  let weight_through = 10. *. weigh rules Around_boxes
  and weight_cross = 3. *. weigh rules Uncrossed
  and weight_near = weigh rules Nearer in
  let cost at =
    let boxes = Array.of_list (List.map rect at) in
    let middle = Array.map centre boxes in
    let ends = Array.map (fun (a, b, _) -> (middle.(a), middle.(b))) joined in
    let long = Array.map length ends in
    let sum = ref 0. in
    let add w = sum := !sum +. w in
    Array.iteri
      (fun i (a, b, k) ->
        add (k *. long.(i) /. 1000.);
        Array.iteri
          (fun n r ->
            if n <> a && n <> b && enters ~room:8. ends.(i) r then
              add weight_through)
          boxes;
        for j = i + 1 to Array.length joined - 1 do
          let c, d, m = joined.(j) in
          if
            (k > m && long.(i) > long.(j) +. 0.5)
            || (m > k && long.(j) > long.(i) +. 0.5)
          then add weight_near;
          if a <> c && a <> d && b <> c && b <> d && cross ends.(i) ends.(j)
          then add weight_cross
        done)
      joined;
    !sum
  in
  let cells =
    List.concat_map
      (fun r -> List.init side (fun c -> (c, r)))
      (List.init side Fun.id)
  in
  let changes at =
    List.concat
      (List.mapi
         (fun i here ->
           List.filter_map
             (fun cell ->
               if cell = here then None
               else
                 Some
                   (List.mapi
                      (fun j c ->
                        if j = i then cell else if c = cell then here else c)
                      at))
             cells)
         at)
  in
  let start k =
    let m = List.length cells in
    (* a step that visits every cell once *)
    let rec gcd a b = if b = 0 then a else gcd b (a mod b) in
    let stride =
      let rec go s = if gcd s m = 1 then s else go (s + 1) in
      go (1 + (2 * k))
    in
    List.init n (fun i -> List.nth cells (((i * stride) + k) mod m))
  in
  let at = search cost changes (List.init 8 start) in
  let least f = List.fold_left (fun a c -> min a (f c)) max_int at in
  let c0 = least fst and r0 = least snd in
  let boxes, joins = placed (List.map (fun (c, r) -> (c - c0, r - r0)) at) in
  let most f = List.fold_left (fun a (_, r) -> Float.max a (f r)) 0. boxes in
  let thickest = List.fold_left (fun a (_, _, k) -> Float.max a k) 1. lines in
  let unit = Float.min 3. (15. /. thickest) in
  {
    width = most (fun r -> r.x +. r.w) +. 30.;
    height = most (fun r -> r.y +. r.h) +. 20.;
    items =
      List.map (fun (_, _, k, a, b) -> Joining (a, b, unit *. k)) joins
      @ List.map
          (fun m ->
            Block
              (List.assoc (name m) boxes, level Shape m = Some (Word "rounded")))
          marks;
    texts =
      titles
      @ List.map
          (fun m ->
            let r = List.assoc (name m) boxes in
            text ~bold:true (fst (centre r)) (r.y +. 14.) [ label m ])
          marks;
    boxes;
    joins;
    columns = [];
    crossed = 0;
  }

(** Layouts already found, as the check and the drawing ask for the same. *)
let found : ((rules * part) * t) list ref = ref []

let make rules (p : part) =
  match List.assoc_opt (rules, p) !found with
  | Some l -> l
  | None ->
      let l =
        if of_shape Box p.marks <> [] then network rules p else sequence rules p
      in
      found := ((rules, p), l) :: !found;
      l

(** Whether a rule speaks of what this diagram has. *)
let applies (p : part) r =
  let sorts =
    List.map sort_of (of_shape Column p.marks) |> List.sort_uniq compare
  in
  match (r, of_shape Box p.marks <> []) with
  | Apart Text, _ -> true
  | (Apart Box | Around_boxes | Uncrossed | Nearer), boxes -> boxes
  | Short, boxes -> not boxes
  | Left_of (a, b), boxes ->
      (not boxes) && a <> b && List.mem a sorts && List.mem b sorts
  | Apart _, _ -> false

(** Where the places found break a rule, in words. *)
let broken (l : t) r : string list =
  let quote t = "\"" ^ String.concat " " t.lines ^ "\"" in
  match r with
  | Apart Box ->
      List.filter_map
        (fun ((a, r), (b, s)) ->
          if overlap r s then Some (a ^ " overlaps " ^ b) else None)
        (twos l.boxes)
  | Apart _ ->
      List.filter_map
        (fun (a, b) ->
          if overlap a.at b.at then Some (quote a ^ " overlaps " ^ quote b)
          else None)
        (twos l.texts)
  | Around_boxes ->
      List.map
        (fun (a, b, n) ->
          Printf.sprintf "the line between %s and %s passes through %s" a b n)
        (through l.boxes l.joins)
  | Uncrossed ->
      List.map
        (fun ((a, b, _, _, _), (c, d, _, _, _)) ->
          Printf.sprintf
            "the lines between %s and %s and between %s and %s cross" a b c d)
        (crossings l.joins)
  | Left_of (a, b) ->
      if misplaced l.columns a b > 0 then
        [ Printf.sprintf "a %s is left of a %s" b a ]
      else []
  | Nearer ->
      List.map
        (fun ((a, b, n, _, _), (c, d, k, _, _)) ->
          let (a, b), (c, d) =
            if n > k then ((a, b), (c, d)) else ((c, d), (a, b))
          in
          Printf.sprintf "%s and %s are farther apart than %s and %s" a b c d)
        (farther l.joins)
  | Short -> []
