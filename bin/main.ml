open Vis

let usage =
  "vis: visualizations described in words, checked and drawn\n\n\
  \  vis check FILE         what is wrong with each description in a file,\n\
  \                         what it leaves unsaid, and what the tool chose\n\
  \  vis draw FILE NAME     the visualization as SVG, as it is at first\n\
  \       --after \"a point in Q3 is pressed\"\n\
  \                         as it is after a press; may be given again.\n\
  \                         For a form: \"customer is Ana Lima\", or \"the\n\
  \                         button is pressed, ending booked, giving J-6\"\n\
  \       --step \"Drop the right\"\n\
  \                         as it is at a step; presses follow from it\n\
  \       -o OUT            write to a file\n\n\
   A description may name others in its own file or in the .vis files beside \
   it.\n\n\
   Exit codes: 0 when all is well, 1 when there are problems, 2 when something\n\
   could not be read, or cannot be drawn by this version.\n"

let fail code m =
  prerr_endline m;
  exit code

let load file =
  match Library.load file with Error m -> fail 2 (file ^ ": " ^ m) | Ok x -> x

let check file =
  let own, library = load file in
  let base = Filename.basename file in
  (* One subject may stand for every visualization that gives none. *)
  let stray =
    let subjects = Library.subjects own in
    let taken =
      List.length subjects = 1 && List.exists Library.without_subject own
    in
    List.filter
      (fun n -> Reader.start n = None && not (taken && List.mem n subjects))
      own
  in
  List.iter
    (fun (n : Source.node) ->
      Printf.printf
        "\"%s\" does not begin a template or a visualization. [line %d]\n"
        n.text n.line)
    stray;
  let mine =
    List.filter (fun (e : Library.entry) -> e.file = base) library.entries
  in
  if mine = [] then
    fail 2 (file ^ ": there is no description here that this version reads.");
  let reports =
    List.map
      (fun (e : Library.entry) ->
        if Form.is_form e.node then fst (Form.run library e)
        else fst (Check.run library e))
      mine
  in
  print_string (String.concat "\n" (List.map (Check.print base) reports));
  if
    stray <> []
    || List.exists (fun r -> Check.unread r || Check.undrawn r) reports
  then exit 2;
  if List.exists (fun (r : Check.report) -> r.problems <> []) reports then
    exit 1

let write out svg =
  match out with
  | None -> print_string svg
  | Some f -> (
      try Out_channel.with_open_bin f (fun c -> output_string c svg)
      with Sys_error m -> fail 2 m)

(** A form, after what a viewer does. *)
let draw_form library (e : Library.entry) after out =
  match Form.run library e with
  | _, Some ctx ->
      let view =
        List.fold_left
          (fun v what ->
            match Form.act ctx v what with Ok v -> v | Error m -> fail 1 m)
          [] after
      in
      write out (Form.draw ctx view)
  | r, None ->
      prerr_string (Check.print e.file r);
      exit (if Check.unread r then 2 else 1)

let draw file name step after out =
  let _, library = load file in
  match Library.find library name with
  | [ ({ kind = Visualization; _ } as e) ] when Form.is_form e.node ->
      if step <> None then fail 1 (Printf.sprintf "\"%s\" has no steps." name);
      draw_form library e after out
  | [ ({ kind = Visualization; _ } as e) ] -> (
      match Check.run library e with
      | { problems = []; _ }, Some (ctx, d) ->
          if d.parameters <> [] then
            fail 1
              (Printf.sprintf
                 "\"%s\" needs its parameters filled, so it is drawn only as \
                  part of another."
                 name);
          let d = Scene.effective ctx d in
          let view st = Scene.parts ctx [] d [] st in
          let start =
            match step with
            | None -> Scene.at_first ctx d
            | Some s -> (
                let rec index i = function
                  | (x : Model.step) :: _ when x.step = s -> Some i
                  | _ :: r -> index (i + 1) r
                  | [] -> None
                in
                match index 1 d.steps with
                | Some k -> Scene.at_step ctx d k
                | None ->
                    fail 1 (Printf.sprintf "\"%s\" has no step \"%s\"." name s))
          in
          let state =
            List.fold_left
              (fun st ev ->
                match Scene.event ev with
                | None ->
                    fail 1
                      (Printf.sprintf
                         "\"%s\" is not a press this version can read." ev)
                | Some (shape, w) -> (
                    match Scene.press (view st) shape w st with
                    | Ok st -> st
                    | Error m -> fail 1 m))
              start after
          in
          let controls =
            match d.controls with
            | Some (cs, _) when d.steps <> [] -> cs
            | _ -> []
          in
          let svg =
            match view state with
            | [ p ] when Ring.is_ring p ->
                Ring.draw ~styles:(List.map fst d.styles) name p
            | ps -> Svg.draw ~controls ~rules:(Check.rules d) name ps
          in
          write out svg
      | r, _ ->
          prerr_string (Check.print e.file r);
          exit (if Check.unread r || Check.undrawn r then 2 else 1))
  | [] ->
      fail 2
        (Printf.sprintf "There is no visualization \"%s\" in %s or beside it."
           name file)
  | _ -> fail 2 (Printf.sprintf "\"%s\" is not one visualization." name)

let () =
  let rec options step after out = function
    | "--after" :: e :: r -> options step (after @ [ e ]) out r
    | "--step" :: s :: r when step = None -> options (Some s) after out r
    | "-o" :: f :: r when out = None -> options step after (Some f) r
    | [] -> Some (step, after, out)
    | _ -> None
  in
  match List.tl (Array.to_list Sys.argv) with
  | [ "check"; file ] -> check file
  | "draw" :: file :: name :: rest -> (
      match options None [] None rest with
      | Some (step, after, out) -> draw file name step after out
      | None -> fail 2 usage)
  | _ -> fail 2 usage
