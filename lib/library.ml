(** The descriptions a file can name: its own, and those of the .vis files
    beside it. One is read only when it is asked for. *)

type entry = {
  name : string;
  kind : Model.kind;
  node : Source.node;
  file : string;
}

type t = { entries : entry list; unread : (string * string) list }

let of_file path =
  match In_channel.with_open_bin path In_channel.input_all with
  | exception Sys_error m -> Error m
  | text -> (
      match Source.parse text with
      | exception Source.Error (line, m) ->
          Error (Printf.sprintf "%s [line %d]" m line)
      | nodes -> Ok nodes)

let load path =
  match of_file path with
  | Error m -> Error m
  | Ok own ->
      let dir = Filename.dirname path and base = Filename.basename path in
      let beside =
        Sys.readdir dir |> Array.to_list |> List.sort compare
        |> List.filter (fun f -> Filename.check_suffix f ".vis" && f <> base)
        |> List.map (fun f -> (f, of_file (Filename.concat dir f)))
      in
      let entries file nodes =
        List.filter_map
          (fun node ->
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
            unread =
              List.filter_map
                (fun (f, r) ->
                  match r with Error m -> Some (f, m) | Ok _ -> None)
                beside;
          } )

let find lib name = List.filter (fun e -> e.name = name) lib.entries
