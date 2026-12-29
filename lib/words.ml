(** Cutting a line into its words. Nothing inside double quotes is cut. *)

let drop prefix s =
  let n = String.length prefix in
  if String.length s >= n && String.sub s 0 n = prefix then
    Some (String.trim (String.sub s n (String.length s - n)))
  else None

let drop_end suffix s =
  let n = String.length suffix and l = String.length s in
  if l >= n && String.sub s (l - n) n = suffix then
    Some (String.trim (String.sub s 0 (l - n)))
  else None

(** The text before and after the first [sep] outside quotes. *)
let cut sep s =
  let n = String.length sep and l = String.length s in
  let rec go i quoted =
    if i + n > l then None
    else if s.[i] = '"' then go (i + 1) (not quoted)
    else if (not quoted) && String.sub s i n = sep then
      Some
        ( String.trim (String.sub s 0 i),
          String.trim (String.sub s (i + n) (l - i - n)) )
    else go (i + 1) quoted
  in
  go 0 false

let rec split sep s =
  match cut sep s with
  | None -> [ String.trim s ]
  | Some (a, b) -> a :: split sep b

let quoted s =
  let l = String.length s in
  if
    l >= 2
    && s.[0] = '"'
    && s.[l - 1] = '"'
    && not (String.contains (String.sub s 1 (l - 2)) '"')
  then Some (String.sub s 1 (l - 2))
  else None

let without_article s =
  List.find_map (fun a -> drop a s) [ "the "; "an "; "a " ]
  |> Option.value ~default:s

(** [KEY: REST], or [KEY:] with nothing after it. *)
let key s =
  match cut ": " s with
  | Some (k, rest) -> Some (k, rest)
  | None -> Option.map (fun k -> (k, "")) (drop_end ":" s)

let list = String.concat ", "

(** A number as a person writes one: digits, with a sign or a decimal point. Not
    [0x3E], [1_000] or [1e5]. *)
let number s =
  let digits = String.exists (fun c -> c >= '0' && c <= '9') s in
  let plain c = (c >= '0' && c <= '9') || c = '.' || c = '-' || c = '+' in
  if digits && String.for_all plain s then float_of_string_opt s else None
