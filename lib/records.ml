(** A subject that is a data model: the parts of a Vivace .data file a form
    needs. Its record types and their fields, how its operations are asked for
    and end, and its example records, in tables. What an operation does, and
    when it ends which way, is the model's own and is not looked into. *)

open Words

type field = {
  field : string;
  points_to : string option;  (** the type of record it holds *)
  if_any : bool;
}

type kind = {
  kind : string;
  plural : string;
  fields : field list;
  identified : string option;
}

type piece = Said of string | Slot of string

type operation = {
  sentence : string;
  pieces : piece list option;
      (** [None] when it has slots this version does not read *)
  ends : string list;  (** the ordinary one first; empty when it has only one *)
  gives : string option;  (** the type of record *)
}

type row = (string * string) list
type set = { set : string; line : int; body : Source.node list }

type t = {
  file : string;
  name : string;
  kinds : kind list;
  operations : operation list;
  sets : set list;
}

(** [book a job for {bicycle}]: its words, and the type of each slot. *)
let pieces kinds s =
  let rec go acc s =
    match String.index_opt s '{' with
    | None -> Some (List.rev (if s = "" then acc else Said s :: acc))
    | Some i -> (
        match String.index_from_opt s i '}' with
        | None -> None
        | Some j ->
            let slot = String.sub s (i + 1) (j - i - 1) in
            let acc = if i = 0 then acc else Said (String.sub s 0 i) :: acc in
            if List.exists (fun k -> k.kind = slot) kinds then
              go (Slot slot :: acc)
                (String.sub s (j + 1) (String.length s - j - 1))
            else None)
  in
  if String.contains s '[' then None else go [] s

let kind_of sink (n : Source.node) =
  match Option.map without_article (drop_end " has:" n.text) with
  | None -> None
  | Some head ->
      let kind, plural =
        match cut " (" head with
        | Some (k, p) -> (k, Option.value ~default:(k ^ "s") (drop_end ")" p))
        | None -> (head, head ^ "s")
      in
      let identified = ref None in
      let fields =
        List.filter_map
          (fun (c : Source.node) ->
            match key c.text with
            | Some (("about" | "record of"), _) -> None
            | Some ("identified by", f) ->
                identified := Some f;
                None
            | Some (field, takes) when takes <> "" -> (
                match split ", " takes with
                | first :: more ->
                    Some
                      {
                        field;
                        points_to =
                          (match (drop "a " first, drop "an " first) with
                          | Some k, _ | _, Some k ->
                              if drop "list of " k = None then Some k else None
                          | _ -> None);
                        if_any = List.mem "if any" more;
                      }
                | [] -> None)
            | _ ->
                Reader.unread sink c "as a field of a record";
                None)
          n.children
      in
      Some { kind; plural; fields; identified = !identified }

let operation kinds (n : Source.node) =
  let under k =
    List.find_map
      (fun (c : Source.node) ->
        match key c.text with Some (x, v) when x = k -> Some v | _ -> None)
      n.children
  in
  {
    sentence = n.text;
    pieces = pieces kinds n.text;
    ends = (match under "ends" with Some e -> split ", " e | None -> []);
    gives = Option.map without_article (under "gives");
  }

let read sink file name (nodes : Source.node list) =
  let kinds = List.filter_map (kind_of sink) nodes in
  {
    file;
    name;
    kinds;
    operations =
      List.concat_map
        (fun (n : Source.node) ->
          if n.text = "operations:" then List.map (operation kinds) n.children
          else [])
        nodes;
    sets =
      List.filter_map
        (fun (n : Source.node) ->
          Option.map
            (fun set -> { set; line = n.line; body = n.children })
            (drop "examples: " n.text))
        nodes;
  }

(** The records of one type in an example set. *)
let rows sink (set : set) (k : kind) : row list =
  List.iter
    (fun (n : Source.node) ->
      if key n.text <> None && drop "from:" n.text <> None then
        Reader.problem sink n.line
          "\"%s\" cannot be read by this version: it changes another set of \
           examples."
          set.set)
    set.body;
  let cells (r : Source.node) =
    match Option.bind (drop "|" r.text) (drop_end "|") with
    | Some inner -> Some (List.map String.trim (String.split_on_char '|' inner))
    | None ->
        Reader.unread sink r "as a row of a table";
        None
  in
  match
    List.find_opt (fun (n : Source.node) -> n.text = k.plural ^ ":") set.body
  with
  | None -> []
  | Some n -> (
      match n.children with
      | [] -> []
      | head :: rest -> (
          match cells head with
          | None -> []
          | Some heads ->
              List.iter
                (fun h ->
                  if not (List.exists (fun f -> f.field = h) k.fields) then
                    Reader.problem sink head.line "A %s has no \"%s\"." k.kind h)
                heads;
              List.filter_map
                (fun (r : Source.node) ->
                  match cells r with
                  | Some vs when List.length vs = List.length heads ->
                      Some
                        (List.filter
                           (fun (_, v) -> v <> "")
                           (List.combine heads vs))
                  | Some vs ->
                      Reader.problem sink r.line
                        "This row has %d values for %d columns."
                        (List.length vs) (List.length heads);
                      None
                  | None -> None)
                rest))
