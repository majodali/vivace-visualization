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
  | Some (For_each _) | None -> None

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
          ends = None;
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
          arranged = [];
          children = [];
          added = false;
          tells = [];
          fixed = [];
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
    | Some Along -> " along it"
    | Some Corner -> " in its corner"
    | Some Foot -> " at its foot"
    | Some Centre -> " in the centre of the ring"
    | None -> ""
  in
  let has s es = List.exists (fun (e : element) -> e.shape = s) es in
  let joins (e : element) = List.mem_assoc Joins e.relations in
  let ring = has Ring es in
  let cells = cells && not ring in
  let network = has Box es && not ring in
  let diagram =
    (not ring)
    && (network
       || List.exists (fun s -> has s es) [ Column; Arrow; Frame ]
       || List.exists joins es)
  in
  let one parent (e : element) =
    let large = e.shape = Text && List.mem "large" e.arranged in
    let what =
      (if e.shape = Upright_line || e.shape = Arrow then "an "
       else if large then "a large "
       else "a ")
      ^ shape_name e.shape ^ place e.place
    in
    let can =
      if ring then
        match (parent, e.shape, e.place) with
        | None, Text, Some (Top | Centre)
        | None, (Ring | Note), _
        | Some Ring, Tick, _
        | Some Note, (Text | Picture), None ->
            (not large) || e.place = Some Top
        | _ -> false
      else if large then false
      else if diagram && not cells then
        match (network, parent, e.shape, e.place) with
        | _, None, Text, Some Top | false, None, (Column | Arrow | Frame), _ ->
            true
        | false, None, Text, None -> List.mem_assoc Beneath e.relations
        | false, Some Column, Text, Some Top
        | false, Some Arrow, Text, Some Along
        | false, Some Frame, Text, Some (Corner | Foot)
        | true, None, Box, _
        | true, Some Box, Text, Some Within ->
            true
        | true, None, Line, _ -> joins e
        | _ -> false
      else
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
            | Some p ->
                (if p = Arrow then "for an " else "for a ") ^ shape_name p
            | None when ring -> "in a drawing with a ring"
            | None when cells -> "in a drawing with a row of cells"
            | None when network -> "in a diagram of boxes"
            | None when diagram -> "in a diagram of columns"
            | None -> "in a chart") );
      ]
    else
      let shows, needs =
        match e.shape with
        | Line when joins e -> ([ Thickness ], [])
        | Line -> ([ Colour ], [])
        | Column | Box -> ([ Shape ], [])
        | Arrow -> ([ Down ], [ Down ])
        | Frame -> ([], [])
        | Point -> ([ Across; Up ], [ Across; Up ])
        | Bar -> ([ Length; Colour ], [ Length ])
        | Upright_line -> ([ Across ], [ Across ])
        | Cell -> ([ Strength; Outline; Fill ], [])
        | Tick -> ([ Colour ], [])
        | Text | Panel | Source_elements | Ring | Note | Picture -> ([], [])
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
                    | Down -> "place down"
                    | p -> property_name p) ))
          needs
      @
      let several s =
        List.length (List.filter (fun (c : element) -> c.shape = s) e.children)
        > 1
      in
      match e.shape with
      | Ring when not (has Tick e.children) ->
          [ (e.line, "a ring without ticks") ]
      | Ring when several Tick -> [ (e.line, "a ring with two sorts of tick") ]
      | Note when e.relations = [] ->
          [ (e.line, "a note when nothing says what it is beside") ]
      | Note when e.children = [] -> [ (e.line, "a note with nothing in it") ]
      | Note when several Text || several Picture ->
          [ (e.line, "a note with two texts or two pictures") ]
      | Line when joins e || has Point e.children -> []
      | Line -> [ (e.line, "a line without points") ]
      | Arrow when List.length e.relations < 2 ->
          [ (e.line, "an arrow when nothing says what it goes from and to") ]
      | Arrow when not (has Column es) ->
          [ (e.line, "an arrow where there are no columns") ]
      | Frame when e.relations = [] ->
          [ (e.line, "a frame when nothing says what it is around") ]
      | Frame when not (has Arrow es) ->
          [ (e.line, "a frame where there are no arrows") ]
      | Text when List.mem_assoc Beneath e.relations && not (has Arrow es) ->
          [ (e.line, "a text beneath arrows where there are none") ]
      | (Column | Box)
        when not (List.exists (fun (c : element) -> c.shape = Text) e.children)
        ->
          [ (e.line, Printf.sprintf "%s without a text" what) ]
      | _ -> []
  in
  let rec go parent es =
    List.concat_map
      (fun (e : element) ->
        let here = one parent e in
        (* what stands beneath a mark that is not drawn is not said as well *)
        here @ if here = [] then go (Some e.shape) e.children else [])
      es
  in
  (* One of each: a ring, what is in its centre, and a note for each thing. *)
  let second is what =
    match List.filter (fun (_, e) -> is e) part with
    | _ :: (file, (e : element)) :: _ when ring -> [ (file, e.line, what) ]
    | _ -> []
  in
  List.concat_map
    (fun (file, e) ->
      List.map (fun (l, what) -> (file, l, what)) (go None [ e ]))
    part
  @ second (fun (e : element) -> e.shape = Ring) "a second ring"
  @ second
      (fun (e : element) -> e.place = Some Centre)
      "a second text in the centre of the ring"
  @ second (fun (e : element) -> e.shape = Note) "a second sort of note"
  @ List.filter_map
      (fun (file, (e : element)) ->
        if cells || ring then None
        else if e.shape = Upright_line && not (has Line es) then
          Some
            ( file,
              e.line,
              "an upright line where there are no lines to place it by" )
        else if e.shape = Bar && has Line es then
          Some (file, e.line, "bars and lines in one chart")
        else None)
      part

(** A diagram, placed by Layout. *)
let diagram name (p : part) (l : Layout.t) =
  let b = Buffer.create 4096 in
  let out fmt = Printf.ksprintf (fun s -> Buffer.add_string b (s ^ "\n")) fmt in
  let drawn property =
    List.find_opt (fun g -> g.property = property && g.by = Drawn) p.guides
  in
  let write ?(size = 13) ?(bold = false) ?(anchor = "start") ?(fill = "#222") x
      y s =
    out
      "<text x=\"%s\" y=\"%s\" font-size=\"%d\"%s text-anchor=\"%s\" \
       fill=\"%s\">%s</text>"
      (n x) (n y) size
      (if bold then " font-weight=\"bold\"" else "")
      anchor fill (escape s)
  in
  let block (r : Layout.rect) rounded =
    out
      "<rect x=\"%s\" y=\"%s\" width=\"%s\" height=\"%s\" rx=\"%s\" \
       fill=\"#eef2f7\" stroke=\"#333\" stroke-width=\"1.5\"/>"
      (n r.x) (n r.y) (n r.w) (n r.h)
      (if rounded then n (r.h /. 2.) else "0")
  in
  let line ?(dash = false) (x1, y1) (x2, y2) stroke width =
    out
      "<line x1=\"%s\" y1=\"%s\" x2=\"%s\" y2=\"%s\" stroke=\"%s\" \
       stroke-width=\"%s\"%s/>"
      (n x1) (n y1) (n x2) (n y2) stroke (n width)
      (if dash then " stroke-dasharray=\"4 4\"" else "")
  in
  (* The keys, a row for each. *)
  let shapes =
    match drawn Shape with
    | Some { levels = Some (For_each given); _ } ->
        let shown =
          List.filter_map
            (fun m ->
              match shown Shape m with Some (_, Word w) -> Some w | _ -> None)
            p.marks
        in
        List.filter (fun (_, l) -> List.mem l shown) given
    | _ -> []
  in
  let thick =
    match drawn Thickness with
    | None -> []
    | Some _ ->
        List.filter_map (fun (_, _, k, _, _) -> Some k) l.joins
        |> List.sort_uniq compare
  in
  let down = drawn Down in
  let row = 28. in
  let rows =
    List.length (List.filter Fun.id [ shapes <> []; thick <> []; down <> None ])
  in
  let field property =
    match drawn property with Some g -> g.field | None -> ""
  in
  let key_width =
    List.fold_left Float.max 0.
      [
        List.fold_left (fun a (w, _) -> a +. 52. +. Layout.wide 13 w) 40. shapes;
        (50. *. float_of_int (List.length thick))
        +. Layout.wide 13 (field Thickness)
        +. 60.;
        Layout.wide 13 (field Down) +. 140.;
      ]
  in
  let width = Float.max l.width key_width in
  let height = l.height +. (row *. float_of_int rows) +. 10. in
  out
    "<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 %.0f %.0f\" \
     width=\"%.0f\" height=\"%.0f\" font-family=\"Helvetica, Arial, \
     sans-serif\" role=\"img\" aria-label=\"%s\">"
    width height width height (escape name);
  out "<rect width=\"100%%\" height=\"100%%\" fill=\"white\"/>";
  List.iter
    (function
      | Layout.Block (r, rounded) -> block r rounded
      | Life (x, y0, y1) -> line ~dash:true (x, y0) (x, y1) "#aaa" 1.
      | Goes (x0, x1, y) ->
          let d = if x1 > x0 then -1. else 1. in
          line (x0, y) (x1 +. (d *. 8.), y) "#222" 1.5;
          out "<path d=\"M%s %s L%s %s L%s %s Z\" fill=\"#222\"/>" (n x1) (n y)
            (n (x1 +. (d *. 10.)))
            (n (y -. 5.))
            (n (x1 +. (d *. 10.)))
            (n (y +. 5.))
      | Joining (a, b, w) -> line a b "#8092a6" w
      | Note r ->
          out
            "<rect x=\"%s\" y=\"%s\" width=\"%s\" height=\"%s\" \
             fill=\"#f6efdc\" stroke=\"#7a5c1e\"/>"
            (n r.x) (n r.y) (n r.w) (n r.h)
      | Around (r, tab) ->
          out
            "<rect x=\"%s\" y=\"%s\" width=\"%s\" height=\"%s\" fill=\"none\" \
             stroke=\"#7a5c1e\" stroke-width=\"1.5\"/>"
            (n r.x) (n r.y) (n r.w) (n r.h);
          if tab.w > 0. then
            out
              "<rect x=\"%s\" y=\"%s\" width=\"%s\" height=\"%s\" \
               fill=\"#f6efdc\" stroke=\"#7a5c1e\"/>"
              (n tab.x) (n tab.y) (n tab.w) (n tab.h))
    l.items;
  List.iter
    (fun (t : Layout.text) ->
      List.iteri
        (fun i s ->
          let x, anchor =
            match t.anchor with
            | Start -> (t.at.x, "start")
            | Middle -> (t.at.x +. (t.at.w /. 2.), "middle")
          in
          write ~size:t.size ~bold:t.bold ~anchor x
            (t.at.y +. 12. +. (Layout.line_height *. float_of_int i))
            s)
        t.lines)
    l.texts;
  let y = ref l.height in
  let next () = y := !y +. row in
  if shapes <> [] then begin
    ignore
      (List.fold_left
         (fun x (w, level) ->
           block { x; y = !y; w = 30.; h = 16. } (level = "rounded");
           write ~fill:"#555" (x +. 38.) (!y +. 13.) w;
           x +. 52. +. Layout.wide 13 w)
         20. shapes);
    next ()
  end;
  if thick <> [] then begin
    let unit =
      List.fold_left
        (fun a -> function Layout.Joining (_, _, w) -> Float.max a w | _ -> a)
        0. l.items
      /. List.fold_left Float.max 1. thick
    in
    let x =
      List.fold_left
        (fun x k ->
          line (x, !y +. 8.) (x +. 24., !y +. 8.) "#8092a6" (unit *. k);
          write ~fill:"#555" (x +. 30.) (!y +. 13.) (show (Number k));
          x +. 50.)
        20. thick
    in
    write ~fill:"#555" (x +. 4.) (!y +. 13.) (field Thickness);
    next ()
  end;
  if down <> None then
    write ~fill:"#555" 20. (!y +. 13.) ("from the top down: " ^ field Down);
  out "</svg>";
  Buffer.contents b

let draw ?(controls = []) ?(rules = { Layout.must = []; should = [] }) name
    (ps : part list) =
  match ps with
  | [ p ] when Layout.is_diagram p -> diagram name p (Layout.make rules p)
  | _ ->
      if List.exists (fun (p : part) -> of_shape Cell p.marks <> []) ps then
        cells name controls ps
      else
        let b = Buffer.create 4096 in
        let out fmt =
          Printf.ksprintf (fun s -> Buffer.add_string b (s ^ "\n")) fmt
        in
        let text ?(size = 13) ?(bold = false) ?(anchor = "start")
            ?(fill = "#333") x y s =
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
            List.find_opt
              (fun g -> g.property = property && g.by = Drawn)
              p.guides
          in
          let fill m =
            match shown Colour m with
            | Some (f, v) -> (
                match colour p.table f v with
                | Some (_, c) -> c
                | None -> "#333")
            | None -> "#333"
          in
          List.iteri
            (fun i m ->
              text
                ~size:(if m.title then 18 else 14)
                ~bold:m.title (left +. 50.)
                (36. +. (20. *. float_of_int i))
                m.text)
            (List.filter
               (fun m -> m.shape = Text && m.place = Some Top)
               p.marks);
          Option.iter
            (fun g ->
              let words =
                match field_of p.table g.field with
                | Some f -> f.words
                | None -> []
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
            if v > high +. (step /. 2.) then []
            else v :: ticks step high (v +. step)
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
                        text ~anchor:"middle" (x_of f.name (Word w))
                          (bottom +. 22.) w)
                      f.words
                | None -> ())
              (drawn Across)
          end;
          List.iter
            (fun m ->
              match shown Across m with
              | Some (f, v) ->
                  line ~width:1.5 (x_of f v) (top -. 14.) (x_of f v) bottom
                    "#333"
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
                    out "<circle cx=\"%s\" cy=\"%s\" r=\"%s\" fill=\"%s\"/>"
                      (n x) (n y) (n r) c)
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
                  "<rect x=\"%s\" y=\"%s\" width=\"%s\" height=\"%s\" \
                   fill=\"%s\"/>"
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
