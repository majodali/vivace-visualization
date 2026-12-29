(** A ring of ticks with notes around it: where each goes, and its drawing. As
    in Layout, the places found are checked against the rules, and not taken on
    trust. *)

open Model
open Scene

let is_ring (p : part) = List.exists (fun m -> m.shape = Ring) p.marks

(** The wishes of [style:] that are followed. *)
let styles = [ "hand-drawn" ]

let outer = 150.
let inner = 124.
let picture = 46.
let gap = 9.
let pi = 4. *. atan 1.

type note = {
  name : string;
  mark : mark;
  first : float;  (** where its ticks begin and end, clockwise from the top *)
  last : float;
  from : float;  (** where on the ring its line starts *)
  at : Layout.rect;
  lines : string list;
}

type t = {
  box : Layout.rect;  (** everything, with the ring's centre at 0, 0 *)
  notes : note list;
  heads : (Layout.rect * string * int * bool) list;
      (** the texts at the top, each with its size and whether it is bold *)
  centre : (Layout.rect * string list) option;
  clock : bool;
}

(** From an angle clockwise from the top. *)
let point r a = (r *. sin a, -.r *. cos a)

let grow k (r : Layout.rect) : Layout.rect =
  { x = r.x -. k; y = r.y -. k; w = r.w +. (2. *. k); h = r.h +. (2. *. k) }

(** The point of a box nearest to another. *)
let nearest (r : Layout.rect) (x, y) =
  ( Float.max r.x (Float.min (r.x +. r.w) x),
    Float.max r.y (Float.min (r.y +. r.h) y) )

(** What a line from the ring joins, for a note at its place. *)
let leader n =
  let a = point (outer +. 9.) n.from in
  (a, nearest (grow 4. n.at) a)

let conflict a b =
  let line x y =
    let p, q = leader x in
    Layout.enters (p, q) (grow 2. y.at)
  in
  Layout.overlap (grow 5. a.at) (grow 5. b.at) || line a b || line b a

(** The places a note could have, the best first: by the middle of its ticks,
    close to the ring. *)
let places (n : note) =
  let middle = (n.first +. n.last) /. 2. in
  let steps l =
    List.concat_map (fun x -> if x = 0. then [ 0. ] else [ x; -.x ]) l
  in
  List.concat_map
    (fun turn ->
      List.map
        (fun away ->
          let a = middle +. turn in
          (* not from the edge of its ticks, where it could be another's *)
          let edge = (n.last -. n.first) /. 4. in
          let from =
            Float.max (n.first +. edge) (Float.min (n.last -. edge) a)
          in
          (* Out along the angle until the box is clear of the ring. *)
          let rec out r =
            let x, y = point r a in
            let at : Layout.rect =
              { n.at with x = x -. (n.at.w /. 2.); y = y -. (n.at.h /. 2.) }
            in
            let nx, ny = nearest at (0., 0.) in
            if Float.hypot nx ny >= outer +. 20. then r else out (r +. 2.)
          in
          let r = out outer in
          let x, y = point (r +. away) a in
          let at : Layout.rect =
            { n.at with x = x -. (n.at.w /. 2.); y = y -. (n.at.h /. 2.) }
          in
          (away +. (90. *. Float.abs turn), { n with from; at }))
        [ 0.; 20.; 40.; 70. ])
    (steps [ 0.; 0.1; 0.2; 0.3; 0.45 ])
  |> List.stable_sort (fun (a, _) (b, _) -> compare a b)

(** The places that cost least of those where no two notes meet; or the first
    choice of each, when none are found in a fair number of tries. *)
let place notes =
  let best = ref None and tries = ref 0 in
  let rec go cost placed = function
    | [] -> best := Some (cost, List.rev placed)
    | options :: rest ->
        List.iter
          (fun (c, n) ->
            incr tries;
            let better =
              match !best with None -> true | Some (b, _) -> cost +. c < b
            in
            if
              !tries < 200_000 && better
              && not (List.exists (conflict n) placed)
            then go (cost +. c) (n :: placed) rest)
          options
  in
  let options = List.map places notes in
  go 0. [] options;
  match !best with
  | Some (_, l) -> l
  | None -> List.map (fun o -> snd (List.hd o)) options

(** Lines in which a number stays with the word after it: [30 min]. *)
let wrap ?bold size room s =
  let kept = '\001' in
  let rec go = function
    | a :: b :: r when Words.number a <> None ->
        (a ^ String.make 1 kept ^ b) :: go r
    | a :: r -> a :: go r
    | [] -> []
  in
  go (String.split_on_char ' ' s)
  |> String.concat " "
  |> Layout.wrap ?bold size room
  |> List.map (String.map (fun c -> if c = kept then ' ' else c))

let build (p : part) : t =
  let ring = List.find (fun m -> m.shape = Ring) p.marks in
  let ticks = of_shape Tick p.marks in
  let each = 2. *. pi /. float_of_int (max 1 (List.length ticks)) in
  let notes =
    List.filter_map
      (fun m ->
        let mine =
          List.mapi (fun i t -> (i, t)) ticks
          |> List.filter (fun (_, (t : mark)) -> t.key = m.key)
          |> List.map (fun (i, _) -> float_of_int i)
        in
        match (mine, List.rev mine) with
        | first :: _, last :: _ ->
            let has s = List.exists (fun c -> c.shape = s) m.children in
            let said =
              List.filter (fun c -> c.shape = Text) m.children
              |> List.map (fun c -> c.text)
              |> String.concat " "
            in
            let bold = m.weight = Strong in
            let lines = if has Text then wrap ~bold 14 130. said else [] in
            let wide =
              List.fold_left
                (fun a l -> Float.max a (Layout.wide ~bold 14 l))
                0. lines
            in
            let pic = if has Picture then picture else 0. in
            let between = if pic > 0. && lines <> [] then gap else 0. in
            Some
              {
                name = (match m.key with Some (_, v) -> show v | None -> "");
                mark = m;
                first = first *. each;
                last = (last +. 1.) *. each;
                from = 0.;
                lines;
                at =
                  {
                    x = 0.;
                    y = 0.;
                    w = pic +. between +. wide;
                    h = Float.max pic (18. *. float_of_int (List.length lines));
                  };
              }
        | _ -> None)
      (List.filter (fun m -> m.shape = Note) p.marks)
    |> place
  in
  let centre =
    List.find_opt (fun m -> m.shape = Text && m.place = Some Centre) p.marks
    |> Option.map (fun m ->
        let lines = Layout.wrap 16 126. m.text in
        let w =
          List.fold_left (fun a l -> Float.max a (Layout.wide 16 l)) 0. lines
        and h = 20. *. float_of_int (List.length lines) in
        if Float.hypot (w /. 2.) (h /. 2.) > inner -. 26. then
          raise
            (Layout.Cannot
               (Printf.sprintf
                  "\"%s\" in the centre of the ring: it is too long" m.text));
        (({ x = -.w /. 2.; y = -.h /. 2.; w; h } : Layout.rect), lines))
  in
  let union (a : Layout.rect) (b : Layout.rect) : Layout.rect =
    let x = Float.min a.x b.x and y = Float.min a.y b.y in
    {
      x;
      y;
      w = Float.max (a.x +. a.w) (b.x +. b.w) -. x;
      h = Float.max (a.y +. a.h) (b.y +. b.h) -. y;
    }
  in
  let r = outer +. 8. in
  let around =
    List.fold_left union
      { x = -.r; y = -.r; w = 2. *. r; h = 2. *. r }
      (List.map (fun n -> n.at) notes)
  in
  let tops =
    List.filter (fun m -> m.shape = Text && m.place = Some Top) p.marks
    |> List.map (fun m ->
        let large = List.mem "large" m.arranged in
        ( (if large then 28 else if m.title then 18 else 14),
          large || m.title,
          m.text ))
  in
  let tall size = float_of_int size *. 1.35 in
  let height = List.fold_left (fun a (s, _, _) -> a +. tall s) 0. tops in
  let middle = around.x +. (around.w /. 2.) in
  let _, heads =
    List.fold_left
      (fun (y, l) (size, bold, s) ->
        let w = Layout.wide ~bold size s in
        ( y +. tall size,
          ( ({ x = middle -. (w /. 2.); y; w; h = tall size } : Layout.rect),
            s,
            size,
            bold )
          :: l ))
      ((around.y -. height -. if tops = [] then 0. else 18.), [])
      tops
  in
  {
    box =
      grow 24. (List.fold_left (fun a (r, _, _, _) -> union a r) around heads);
    notes;
    heads = List.rev heads;
    centre;
    clock = List.mem "like a clock face" ring.arranged;
  }

let found : (part * t) list ref = ref []

let make p =
  match List.assoc_opt p !found with
  | Some l -> l
  | None ->
      let l = build p in
      found := (p, l) :: !found;
      l

let applies (p : part) = function
  | Layout.Apart Note -> of_shape Note p.marks <> []
  | Apart Text -> true
  | _ -> false

let broken (l : t) = function
  | Layout.Apart Note ->
      List.filter_map
        (fun (a, b) ->
          if Layout.overlap a.at b.at then
            Some
              (Printf.sprintf "the note of %s overlaps that of %s" a.name b.name)
          else None)
        (Layout.twos l.notes)
  | Apart Text ->
      (* The centre is inside the ring, and all else outside it. *)
      let texts =
        List.map (fun (r, s, _, _) -> (r, s)) l.heads
        @ List.map (fun n -> (n.at, String.concat " " n.lines)) l.notes
      in
      List.filter_map
        (fun ((a, s), (b, t)) ->
          if Layout.overlap a b then
            Some (Printf.sprintf "\"%s\" overlaps \"%s\"" s t)
          else None)
        (Layout.twos texts)
  | _ -> []

let keyed (p : part) =
  List.find_opt (fun g -> g.property = Colour && g.by = Drawn) p.guides

(** What is settled here that the description leaves open. *)
let chosen (d : Model.t) (p : part) =
  let l = make p in
  [ "each tick in the middle of its place, the first just after the top" ]
  @ (if l.clock then [ "like a clock face: 15, 30, 45 and 60 inside the ring" ]
     else [])
  @ (if l.notes = [] then []
     else
       [
         "each note by the middle of its ticks or as near as there is room, \
          with a line to them in their colour";
       ])
  @ (if of_shape Picture p.marks = [] then []
     else [ "each picture is a drawing in lines, in the colour of its ticks" ])
  @ (if List.exists (fun (s, _) -> s = "hand-drawn") d.styles then
       [
         "hand-drawn: slightly uneven lines, and letters as if written by hand";
       ]
     else [])
  @
  if d.emphasis = [] then []
  else
    [
      "strong is a longer and thicker tick, a bold note and a thicker picture; \
       quiet is thinner";
    ]

(* ---- Drawing ---- *)

let draw ~styles name (p : part) =
  let l = make p in
  let hand = List.mem "hand-drawn" styles in
  let b = Buffer.create 8192 in
  let out fmt = Printf.ksprintf (fun s -> Buffer.add_string b (s ^ "\n")) fmt in
  let n = Svg.n in
  (* Uneven, and the same each time it is drawn. *)
  let seed = ref 7 in
  let off k =
    seed := ((!seed * 1103515245) + 12345) land 0x3fffffff;
    if hand then k *. ((float_of_int (!seed / 1024 mod 2001) /. 1000.) -. 1.)
    else 0.
  in
  let line ?(width = 1.5) (x1, y1) (x2, y2) stroke =
    let k = Float.min 1.3 (Float.hypot (x2 -. x1) (y2 -. y1) /. 14.) in
    let x1 = x1 +. off k and y1 = y1 +. off k in
    let x2 = x2 +. off k and y2 = y2 +. off k in
    out
      "<path d=\"M%s %s Q%s %s %s %s\" fill=\"none\" stroke=\"%s\" \
       stroke-width=\"%s\" stroke-linecap=\"round\"/>"
      (n x1) (n y1)
      (n (((x1 +. x2) /. 2.) +. off (1.4 *. k)))
      (n (((y1 +. y2) /. 2.) +. off (1.4 *. k)))
      (n x2) (n y2) stroke (n width)
  in
  let text ?(size = 14) ?(bold = false) ?(anchor = "middle") ?(fill = "#222") x
      y s =
    out
      "<text x=\"%s\" y=\"%s\" font-size=\"%d\"%s text-anchor=\"%s\" \
       fill=\"%s\">%s</text>"
      (n x) (n y) size
      (if bold then " font-weight=\"bold\"" else "")
      anchor fill (Svg.escape s)
  in
  let colour m =
    match Svg.shown Colour m with
    | Some (f, v) -> Option.fold ~none:"#333" ~some:snd (Svg.colour p.table f v)
    | None -> "#333"
  in
  let ticks = of_shape Tick p.marks in
  let key =
    match Option.bind (keyed p) (fun g -> field_of p.table g.field) with
    | Some f -> f.words
    | None -> []
  in
  let h = l.box.h +. (20. *. float_of_int (List.length key)) in
  out
    "<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 %.0f %.0f\" \
     width=\"%.0f\" height=\"%.0f\" font-family=\"%s\" role=\"img\" \
     aria-label=\"%s\">"
    l.box.w h l.box.w h
    (if hand then
       "'Comic Neue', 'Comic Sans MS', 'Segoe Print', 'Bradley Hand', cursive, \
        sans-serif"
     else "Helvetica, Arial, sans-serif")
    (Svg.escape name);
  out "<rect width=\"100%%\" height=\"100%%\" fill=\"white\"/>";
  out "<g transform=\"translate(%s %s)\">" (n (-.l.box.x)) (n (-.l.box.y));
  List.iter
    (fun ((r : Layout.rect), s, size, bold) ->
      text ~size ~bold
        (r.x +. (r.w /. 2.))
        (r.y +. (float_of_int size *. 0.95))
        s)
    l.heads;
  let each = 2. *. pi /. float_of_int (List.length ticks) in
  let room = each *. inner in
  List.iteri
    (fun i m ->
      let a = (float_of_int i +. 0.5) *. each in
      let a = a +. off (each *. 0.07) in
      let width, r0, r1 =
        match m.weight with
        | Strong -> (Float.min 8. (room *. 0.62), inner -. 5., outer +. 5.)
        | Plain -> (Float.min 5. (room *. 0.4), inner, outer)
        | Quiet -> (Float.min 2.5 (room *. 0.2), inner, outer)
      in
      line ~width (point r0 a) (point r1 a) (colour m))
    ticks;
  if l.clock then
    List.iter
      (fun k ->
        let x, y = point (inner -. 17.) (float_of_int k *. pi /. 30.) in
        text ~size:11 ~fill:"#666" x (y +. 4.) (string_of_int k))
      [ 15; 30; 45; 60 ];
  Option.iter
    (fun ((r : Layout.rect), lines) ->
      List.iteri
        (fun i s -> text ~size:16 0. (r.y +. (20. *. float_of_int i) +. 15.) s)
        lines)
    l.centre;
  List.iter
    (fun note ->
      let c =
        match List.find_opt (fun (t : mark) -> t.key = note.mark.key) ticks with
        | Some t -> colour t
        | None -> "#333"
      in
      let from, upto = leader note in
      line from upto c;
      let bold = note.mark.weight = Strong in
      let pic = List.find_opt (fun m -> m.shape = Picture) note.mark.children in
      let r = note.at in
      Option.iter
        (fun m ->
          out
            "<g transform=\"translate(%s %s) rotate(%s 24 24) scale(%s)\" \
             fill=\"none\" stroke=\"%s\" stroke-width=\"%s\" \
             stroke-linecap=\"round\" stroke-linejoin=\"round\">%s</g>"
            (n r.x)
            (n (r.y +. ((r.h -. picture) /. 2.)))
            (n (off 5.))
            (Printf.sprintf "%.3f" (picture /. 48.))
            c
            (match note.mark.weight with
            | Strong -> "3.2"
            | Plain -> "2.2"
            | Quiet -> "1.4")
            (List.assoc m.text Pictures.all))
        pic;
      let x = r.x +. if pic = None then 0. else picture +. gap in
      let top =
        r.y +. ((r.h -. (18. *. float_of_int (List.length note.lines))) /. 2.)
      in
      List.iteri
        (fun i s ->
          text ~bold ~anchor:"start" x (top +. (18. *. float_of_int i) +. 14.) s)
        note.lines)
    l.notes;
  out "</g>";
  List.iteri
    (fun i w ->
      let y = l.box.h -. 8. +. (20. *. float_of_int i) in
      (match
         Option.bind (keyed p) (fun g -> Svg.colour p.table g.field (Word w))
       with
      | Some (_, c) -> line ~width:5. (24., y -. 5.) (38., y -. 5.) c
      | None -> ());
      text ~size:13 ~anchor:"start" 48. y w)
    key;
  out "</svg>";
  Buffer.contents b
