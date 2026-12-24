(** The renderer: places what a scene holds, and draws it. Every choice made
    here that the description left open is reported by Check. *)

open Model
open Scene

let palette =
  [
    ("blue", "#3b6ea5");
    ("green", "#2e7d5b");
    ("orange", "#c2410c");
    ("purple", "#7a4fa3");
    ("brown", "#8a6d1f");
    ("grey", "#5f6b76");
  ]

let index x l =
  let rec go i = function
    | [] -> None
    | y :: _ when y = x -> Some i
    | _ :: r -> go (i + 1) r
  in
  go 0 l

(** One colour for each word of a field, the same wherever it is shown. *)
let colour (t : table) f v =
  match (field_of t f, v) with
  | Some field, Word w ->
      Option.bind (index w field.words) (fun i -> List.nth_opt palette i)
  | _ -> None

let shown p m =
  List.find_map (fun (q, f, v) -> if p = q then Some (f, v) else None) m.shows

(** A scale from 0: the space between its marks, and where it ends. *)
let scale largest =
  if largest <= 0. then (1., 1.)
  else
    let unit = 10. ** Float.floor (Float.log10 largest) in
    let step =
      List.find
        (fun s -> largest /. s <= 4.)
        [ unit /. 5.; unit /. 2.; unit; 2. *. unit; 5. *. unit ]
    in
    (step, Float.ceil (largest /. step) *. step)

(** The largest value there is of a field, so that a scale does not change when
    the view does. *)
let largest (p : part) property =
  let drawn =
    every (fun _ -> true) p.marks
    |> List.filter_map (fun m ->
        match shown property m with
        | Some (f, Number n) -> Some (f, n)
        | _ -> None)
  in
  let held =
    List.concat_map
      (fun (f, _) ->
        List.filter_map
          (fun r -> match get r f with Some (Number n) -> Some n | _ -> None)
          p.table.records)
      (match drawn with [] -> [] | x :: _ -> [ x ])
  in
  List.fold_left Float.max 0. (held @ List.map snd drawn)

let escape s =
  String.to_seq s
  |> Seq.map (function
    | '&' -> "&amp;"
    | '<' -> "&lt;"
    | '>' -> "&gt;"
    | '"' -> "&quot;"
    | c -> String.make 1 c)
  |> List.of_seq |> String.concat ""

let part_width = 470.
let height = 400.
let top = 84.
let bottom = 340.
let n = Printf.sprintf "%.1f"

(** Move labels apart until each has [gap] beneath the one above it. *)
let apart gap labels =
  let sorted = List.stable_sort (fun (a, _) (b, _) -> compare a b) labels in
  let rec down last = function
    | [] -> []
    | (y, x) :: r ->
        let y = Float.max y (last +. gap) in
        (y, x) :: down y r
  in
  let placed = down neg_infinity sorted in
  let over =
    match List.rev placed with
    | (y, _) :: _ -> Float.max 0. (y -. bottom)
    | [] -> 0.
  in
  List.map (fun (y, x) -> (y -. over, x)) placed

(** What a key says of a level a view state is shown by. *)
let key_words (g : guide) =
  match g.levels with
  | Some (Inside (_, b)) -> Some (b, Printf.sprintf "%s: not %s" b g.field)
  | Some (That (a, _)) -> Some (a, Printf.sprintf "%s: %s" a g.field)
  | Some (When (who, a, cond, v)) ->
      Some (a, Printf.sprintf "%s: %s, when %s is %s" a who cond v)
  | None -> None

let button = function
  | "go back" -> "\u{25C0} Back"
  | "go to the next step" -> "Next \u{25B6}"
  | "play all" -> "\u{25B6} Play all"
  | "go to the first step" -> "First"
  | c -> c

(** Rows of cells: one part, or panels in rows of three. *)
let cells name controls (ps : part list) =
  let b = Buffer.create 4096 in
  let out fmt = Printf.ksprintf (fun s -> Buffer.add_string b (s ^ "\n")) fmt in
  let text ?(size = 13) ?(bold = false) ?(anchor = "start") ?(fill = "#333") x y
      s =
    out
      "<text x=\"%s\" y=\"%s\" font-size=\"%d\"%s text-anchor=\"%s\" \
       fill=\"%s\">%s</text>"
      (n x) (n y) size
      (if bold then " font-weight=\"bold\"" else "")
      anchor fill (escape s)
  in
  let pw = 440. and ph = 160. in
  let count = List.length ps in
  let cols = if count > 1 then min 3 count else 1 in
  let rows = (count + cols - 1) / cols in
  let keyed =
    List.concat_map
      (fun (p : part) ->
        List.filter_map
          (fun g -> if g.by = Drawn then key_words g else None)
          p.guides)
      ps
    |> List.fold_left (fun a x -> if List.mem x a then a else a @ [ x ]) []
  in
  let body = ph *. float_of_int rows in
  let key_h = 24. *. float_of_int (List.length keyed) in
  let ctl_h = if controls = [] then 0. else 44. in
  let width = pw *. float_of_int cols
  and height = body +. key_h +. ctl_h +. 12. in
  out
    "<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 %.0f %.0f\" \
     width=\"%.0f\" height=\"%.0f\" font-family=\"Helvetica, Arial, \
     sans-serif\" role=\"img\" aria-label=\"%s\">"
    width height width height (escape name);
  out "<rect width=\"100%%\" height=\"100%%\" fill=\"white\"/>";
  let level prop m =
    List.find_map (fun (p, _, v) -> if p = prop then Some v else None) m.shows
  in
  let cell x y size m =
    let faint = level Strength m = Some (Word "faint")
    and heavy = level Outline m = Some (Word "heavy")
    and filled = level Fill m = Some (Word "filled") in
    out "<g opacity=\"%s\">" (if faint then "0.3" else "1");
    out
      "<rect x=\"%s\" y=\"%s\" width=\"%s\" height=\"%s\" fill=\"%s\" \
       stroke=\"%s\" stroke-width=\"%s\"/>"
      (n x) (n y) (n size) (n size)
      (if filled then snd (List.hd palette) else "white")
      (if heavy then "#222" else "#999")
      (if heavy then "3" else "1");
    out "</g>"
  in
  List.iteri
    (fun i (p : part) ->
      let left = pw *. float_of_int (i mod cols)
      and dy = ph *. float_of_int (i / cols) in
      if count > 1 then
        out
          "<rect x=\"%s\" y=\"%s\" width=\"%s\" height=\"%s\" fill=\"none\" \
           stroke=\"#ddd\"/>"
          (n (left +. 6.))
          (n (dy +. 6.))
          (n (pw -. 12.))
          (n (ph -. 12.));
      let placed pl =
        List.filter (fun m -> m.shape = Text && m.place = Some pl) p.marks
      in
      List.iter
        (fun m -> text ~size:14 ~bold:true (left +. 20.) (dy +. 28.) m.text)
        (placed Top);
      List.iter (fun m -> text (left +. 20.) (dy +. 52.) m.text) (placed Above);
      List.iteri
        (fun j m ->
          let x = left +. 20. +. (38. *. float_of_int j) and y = dy +. 64. in
          cell x y 34. m;
          let filled = level Fill m = Some (Word "filled") in
          let faint = level Strength m = Some (Word "faint") in
          List.iter
            (fun c ->
              if c.place = Some Within then begin
                out "<g opacity=\"%s\">" (if faint then "0.3" else "1");
                text ~anchor:"middle"
                  ~fill:(if filled then "white" else "#222")
                  (x +. 17.) (y +. 22.) c.text;
                out "</g>"
              end)
            m.children)
        (of_shape Cell p.marks);
      List.iter (fun m -> text (left +. 20.) (dy +. 126.) m.text) (placed Below))
    ps;
  List.iteri
    (fun i (level, words) ->
      let y = body +. (24. *. float_of_int i) in
      let m =
        {
          shape = Cell;
          key = None;
          record = [];
          shows =
            List.filter_map
              (fun p ->
                if List.mem level (levels_of p) then Some (p, "", Word level)
                else None)
              [ Strength; Outline; Fill ];
          text = "";
          place = None;
          title = false;
          weight = Plain;
          children = [];
          added = false;
        }
      in
      cell 20. (y +. 2.) 16. m;
      text ~fill:"#555" 44. (y +. 15.) words)
    keyed;
  ignore
    (List.fold_left
       (fun x c ->
         let label = button c in
         let chars =
           String.fold_left
             (fun k ch -> if Char.code ch land 0xC0 = 0x80 then k else k + 1)
             0 label
         in
         let w = 28. +. (7.5 *. float_of_int chars) in
         let y = body +. key_h +. 8. in
         out
           "<rect x=\"%s\" y=\"%s\" width=\"%s\" height=\"28\" rx=\"5\" \
            fill=\"#f2f2f2\" stroke=\"#bbb\"/>"
           (n x) (n y) (n w);
         text ~anchor:"middle" (x +. (w /. 2.)) (y +. 19.) label;
         x +. w +. 10.)
       20. controls);
  out "</svg>";
  Buffer.contents b

(** What of a part this renderer would leave out, with its file and line.
    [cells] is whether anything in the drawing is a row of cells, as that
    decides how all of it is drawn. Keep it with what [cells] and [draw] do
    below and above: a mark they pass over must be named here. *)
let undrawn ~cells (part : (string * element) list) :
    (string * int * string) list =
  let es = List.map snd part in
  let place = function
    | Some Top -> " at the top"
    | Some Above -> " above the row"
    | Some Below -> " below the row"
    | Some Last_point -> " at the last point"
    | Some Beside -> " beside it"
    | Some Within -> " inside"
    | None -> ""
  in
  let has s es = List.exists (fun (e : element) -> e.shape = s) es in
  let one parent (e : element) =
    let what =
      (if e.shape = Upright_line then "an " else "a ")
      ^ shape_name e.shape ^ place e.place
    in
    let can =
      match (cells, parent, e.shape, e.place) with
      | true, None, Cell, _
      | true, None, Text, Some (Top | Above | Below)
      | true, Some Cell, Text, Some Within
      | false, None, (Line | Bar | Upright_line), _
      | false, None, Text, Some Top
      | false, Some Line, Point, _
      | false, Some Line, Text, Some Last_point
      | false, Some Bar, Text, Some Beside ->
          true
      | _ -> false
    in
    if not can then
      [
        ( e.line,
          Printf.sprintf "%s %s" what
            (match parent with
            | Some p -> "for a " ^ shape_name p
            | None when cells -> "in a drawing with a row of cells"
            | None -> "in a chart") );
      ]
    else
      let shows, needs =
        match e.shape with
        | Line -> ([ Colour ], [])
        | Point -> ([ Across; Up ], [ Across; Up ])
        | Bar -> ([ Length; Colour ], [ Length ])
        | Upright_line -> ([ Across ], [ Across ])
        | Cell -> ([ Strength; Outline; Fill ], [])
        | Text | Panel | Source_elements -> ([], [])
      in
      List.filter_map
        (fun (s : showing) ->
          if List.mem s.property shows then None
          else
            Some
              ( s.at,
                Printf.sprintf "the %s of %s" (property_name s.property) what ))
        e.showings
      @ List.filter_map
          (fun p ->
            if List.exists (fun (s : showing) -> s.property = p) e.showings then
              None
            else
              Some
                ( e.line,
                  Printf.sprintf "%s when nothing says what its %s shows" what
                    (match p with
                    | Across -> "place across"
                    | Up -> "height"
                    | p -> property_name p) ))
          needs
      @
      if e.shape = Line && not (has Point e.children) then
        [ (e.line, "a line without points") ]
      else []
  in
  let rec go parent es =
    List.concat_map
      (fun (e : element) ->
        let here = one parent e in
        (* what stands beneath a mark that is not drawn is not said as well *)
        here @ if here = [] then go (Some e.shape) e.children else [])
      es
  in
  List.concat_map
    (fun (file, e) ->
      List.map (fun (l, what) -> (file, l, what)) (go None [ e ]))
    part
  @ List.filter_map
      (fun (file, (e : element)) ->
        if cells then None
        else if e.shape = Upright_line && not (has Line es) then
          Some
            ( file,
              e.line,
              "an upright line where there are no lines to place it by" )
        else if e.shape = Bar && has Line es then
          Some (file, e.line, "bars and lines in one chart")
        else None)
      part

let draw ?(controls = []) name (ps : part list) =
  if List.exists (fun (p : part) -> of_shape Cell p.marks <> []) ps then
    cells name controls ps
  else
    let b = Buffer.create 4096 in
    let out fmt =
      Printf.ksprintf (fun s -> Buffer.add_string b (s ^ "\n")) fmt
    in
    let text ?(size = 13) ?(bold = false) ?(anchor = "start") ?(fill = "#333") x
        y s =
      out
        "<text x=\"%s\" y=\"%s\" font-size=\"%d\"%s text-anchor=\"%s\" \
         fill=\"%s\">%s</text>"
        (n x) (n y) size
        (if bold then " font-weight=\"bold\"" else "")
        anchor fill (escape s)
    in
    let line ?(width = 1.) x1 y1 x2 y2 stroke =
      out
        "<line x1=\"%s\" y1=\"%s\" x2=\"%s\" y2=\"%s\" stroke=\"%s\" \
         stroke-width=\"%s\"/>"
        (n x1) (n y1) (n x2) (n y2) stroke (n width)
    in
    let width = part_width *. float_of_int (List.length ps) in
    out
      "<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 %.0f %.0f\" \
       width=\"%.0f\" height=\"%.0f\" font-family=\"Helvetica, Arial, \
       sans-serif\" role=\"img\" aria-label=\"%s\">"
      width height width height (escape name);
    out "<rect width=\"100%%\" height=\"100%%\" fill=\"white\"/>";
    let part i (p : part) =
      let left = part_width *. float_of_int i in
      let drawn property =
        List.find_opt (fun g -> g.property = property && g.by = Drawn) p.guides
      in
      let fill m =
        match shown Colour m with
        | Some (f, v) -> (
            match colour p.table f v with Some (_, c) -> c | None -> "#333")
        | None -> "#333"
      in
      List.iteri
        (fun i m ->
          text
            ~size:(if m.title then 18 else 14)
            ~bold:m.title (left +. 50.)
            (36. +. (20. *. float_of_int i))
            m.text)
        (List.filter (fun m -> m.shape = Text && m.place = Some Top) p.marks);
      Option.iter
        (fun g ->
          let words =
            match field_of p.table g.field with Some f -> f.words | None -> []
          in
          ignore
            (List.fold_left
               (fun x w ->
                 (match colour p.table g.field (Word w) with
                 | Some (_, c) ->
                     out
                       "<rect x=\"%s\" y=\"54\" width=\"11\" height=\"11\" \
                        fill=\"%s\"/>"
                       (n x) c
                 | None -> ());
                 text (x +. 16.) 64. w;
                 x +. 34. +. (7.5 *. float_of_int (String.length w)))
               (left +. 50.) words))
        (drawn Colour);
      (* A plot: lines, their points, and upright lines. *)
      let x0 = left +. 60. and x1 = left +. part_width -. 90. in
      let x_of f v =
        match (field_of p.table f, v) with
        | Some field, Word w -> (
            let k = List.length field.words in
            match index w field.words with
            | Some _ when k = 1 -> (x0 +. x1) /. 2.
            | Some i ->
                x0 +. ((x1 -. x0) *. float_of_int i /. float_of_int (k - 1))
            | None -> x0)
        | _ -> x0
      in
      let step, high = scale (largest p Up) in
      let y_of v = bottom -. ((bottom -. top) *. v /. high) in
      let rec ticks step high v =
        if v > high +. (step /. 2.) then [] else v :: ticks step high (v +. step)
      in
      let lines = of_shape Line p.marks in
      if lines <> [] then begin
        Option.iter
          (fun g ->
            List.iter
              (fun v ->
                line x0 (y_of v) x1 (y_of v)
                  (if v = 0. then "#888" else "#e2e2e2");
                text ~anchor:"end" ~fill:"#555" (x0 -. 14.)
                  (y_of v +. 4.)
                  (show (Number v)))
              (ticks step high 0.);
            text ~fill:"#555" (left +. 24.) (top -. 12.) g.field)
          (drawn Up);
        Option.iter
          (fun g ->
            match field_of p.table g.field with
            | Some f ->
                List.iter
                  (fun w ->
                    text ~anchor:"middle" (x_of f.name (Word w)) (bottom +. 22.)
                      w)
                  f.words
            | None -> ())
          (drawn Across)
      end;
      List.iter
        (fun m ->
          match shown Across m with
          | Some (f, v) ->
              line ~width:1.5 (x_of f v) (top -. 14.) (x_of f v) bottom "#333"
          | None -> ())
        (of_shape Upright_line p.marks);
      let at m =
        match (shown Across m, shown Up m) with
        | Some (f, v), Some (_, Number u) -> Some (x_of f v, y_of u)
        | _ -> None
      in
      let labels =
        List.concat_map
          (fun m ->
            let c = fill m in
            let points = List.filter_map at (of_shape Point m.children) in
            let stroke, r =
              match m.weight with
              | Strong -> (4.5, 5.)
              | Plain -> (2.5, 4.)
              | Quiet -> (1.5, 3.)
            in
            out
              "<polyline points=\"%s\" fill=\"none\" stroke=\"%s\" \
               stroke-width=\"%s\"/>"
              (String.concat " "
                 (List.map (fun (x, y) -> n x ^ "," ^ n y) points))
              c (n stroke);
            List.iter
              (fun (x, y) ->
                out "<circle cx=\"%s\" cy=\"%s\" r=\"%s\" fill=\"%s\"/>" (n x)
                  (n y) (n r) c)
              points;
            match List.rev points with
            | [] -> []
            | (x, y) :: _ ->
                List.filter_map
                  (fun l ->
                    if l.place = Some Last_point then
                      Some (y, (x, l.text, c, m.weight))
                    else None)
                  m.children)
          (List.stable_sort
             (fun a b -> compare (a.weight = Strong) (b.weight = Strong))
             lines)
      in
      List.iter
        (fun (y, (x, s, c, w)) ->
          text ~bold:(w = Strong) ~fill:c (x +. 13.) (y +. 4.) s)
        (apart 16. labels);
      (* Bars, from the top. *)
      let bars = of_shape Bar p.marks in
      if bars <> [] then begin
        let label m =
          List.filter (fun c -> c.place = Some Beside) m.children
          |> List.map (fun c -> c.text)
          |> String.concat " "
        in
        let longest =
          List.fold_left (fun a m -> max a (String.length (label m))) 0 bars
        in
        let x0 = left +. 50. in
        let room = part_width -. 80. -. (8. *. float_of_int longest) in
        let step, high = scale (largest p Length) in
        let x_of v = x0 +. (room *. v /. high) in
        let each =
          Float.min 62. ((bottom -. top) /. float_of_int (List.length bars))
        in
        let foot = top +. (each *. float_of_int (List.length bars)) in
        Option.iter
          (fun g ->
            List.iter
              (fun v ->
                line (x_of v) top (x_of v) foot "#e2e2e2";
                text ~anchor:"middle" ~fill:"#555" (x_of v) (foot +. 18.)
                  (show (Number v)))
              (ticks step high 0.);
            text ~fill:"#555" x0 (foot +. 36.) g.field)
          (drawn Length);
        List.iteri
          (fun i m ->
            let y = top +. (each *. float_of_int i) in
            let w =
              match shown Length m with
              | Some (_, Number v) -> x_of v -. x0
              | _ -> 0.
            in
            out
              "<rect x=\"%s\" y=\"%s\" width=\"%s\" height=\"%s\" fill=\"%s\"/>"
              (n x0)
              (n (y +. (each *. 0.12)))
              (n w)
              (n (each *. 0.76))
              (fill m);
            text (x0 +. w +. 10.) (y +. (each /. 2.) +. 5.) (label m))
          bars;
        line x0 top x0 foot "#888"
      end
    in
    List.iteri part ps;
    out "</svg>";
    Buffer.contents b
