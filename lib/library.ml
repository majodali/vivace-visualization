(** The descriptions a file can name: its own, and those of the .vis files
    beside it. One is read only when it is asked for. *)

type entry = {
  name : string;
  kind : Model.kind;
  node : Source.node;
  file : string;
}

type system = { system : string; nodes : Source.node list; from : string }
(** A system in another model, in a .system file beside the descriptions. *)

type t = {
  entries : entry list;
  systems : system list;
  unread : (string * string) list;
}

let of_file path =
  match In_channel.with_open_bin path In_channel.input_all with
  | exception Sys_error m -> Error m
  | text -> (
      match Source.parse text with
      | exception Source.Error (line, m) ->
          Error (Printf.sprintf "%s [line %d]" m line)
      | nodes -> Ok nodes)

(** A subject at the start of a line is that of each visualization in the file
    that does not give its own. *)
let subjects (nodes : Source.node list) =
  List.filter
    (fun (n : Source.node) -> Words.drop "subject:" n.text <> None)
    nodes

let without_subject (n : Source.node) =
  Words.drop "visualization " n.text <> None
  && not
       (List.exists
          (fun (c : Source.node) ->
            Words.drop "subject:" c.text <> None
            || Words.drop "from: " c.text <> None)
          n.children)

let load path =
  match of_file path with
  | Error m -> Error m
  | Ok own ->
      let dir = Filename.dirname path and base = Filename.basename path in
      let beside =
        Sys.readdir dir |> Array.to_list |> List.sort compare
        |> List.filter (fun f -> f <> base)
        |> List.filter (fun f ->
            Filename.check_suffix f ".vis" || Filename.check_suffix f ".system")
        |> List.map (fun f -> (f, of_file (Filename.concat dir f)))
      in
      let systems, beside =
        List.partition (fun (f, _) -> Filename.check_suffix f ".system") beside
      in
      let entries file nodes =
        List.filter_map
          (fun (node : Source.node) ->
            let node =
              match subjects nodes with
              | [ s ] when without_subject node ->
                  { node with children = node.children @ [ s ] }
              | _ -> node
            in
            Option.map
              (fun (kind, name) -> { name; kind; node; file })
              (Reader.start node))
          nodes
      in
      Ok
        ( own,
          {
            entries =
              entries base own
              @ List.concat_map
                  (fun (f, r) ->
                    match r with Ok n -> entries f n | Error _ -> [])
                  beside;
            systems =
              List.concat_map
                (fun (from, r) ->
                  match r with
                  | Error _ -> []
                  | Ok nodes ->
                      List.filter_map
                        (fun (n : Source.node) ->
                          Option.map
                            (fun system -> { system; nodes; from })
                            (Words.drop "system " n.text))
                        nodes)
                systems;
            unread =
              List.filter_map
                (fun (f, r) ->
                  match r with Error m -> Some (f, m) | Ok _ -> None)
                (beside @ systems);
          } )

let find lib name = List.filter (fun e -> e.name = name) lib.entries
