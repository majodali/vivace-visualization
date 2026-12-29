(** The core model, as far as the prototype reads it. docs/reference.md says
    what each part means. *)

type value = Number of float | Word of string

type field = {
  name : string;
  words : string list;
  number : bool;
  ordered : bool;
}
(** A field is of numbers, or of one of a list of words. *)

type record = (string * value) list

type table = {
  table : string;
  fields : field list;
  records : record list;
  values : (string * value) list;  (** single values, as [target: 23] *)
  items : string option;  (** for a list, the field that holds each item *)
  things : (string * table) list;
      (** for a subject in another model: each kind of thing in it, by name *)
}

(** What a property shows, a text says, or an order goes by. *)
type term =
  | Literal of string
  | Name of string  (** a field, a parameter or a view state *)
  | In of string * string  (** [repairs in the quarter] *)
  | Sum of string * string option  (** [the sum of repairs (in the quarter)] *)
  | Of_step of string * bool
      (** [the step's narration]; [true] when [the step's] is carried over from
          the term before, as in [the step's number and name] *)
  | Of_thing of string * string
      (** [the participant's name]: of what the mark is for *)

type property =
  | Across
  | Up
  | Length
  | Colour
  | Strength
  | Outline
  | Fill
  | Down
  | Shape
  | Thickness

(** How a property shows a view state, or one of a list of words, on each mark.
*)
type levels =
  | For_each of (string * string) list
      (** [user is rounded, component is square] *)
  | Inside of string * string  (** [inside is full, outside is faint] *)
  | That of string * string  (** [that cell is heavy, others are thin] *)
  | When of string * string * string * string
      (** [the looked-at cell is filled when found is yes]: the view state that
          names the mark, the level, and the condition *)

type shape =
  | Line
  | Point
  | Bar
  | Text
  | Upright_line
  | Cell
  | Panel
  | Source_elements
  | Column
  | Arrow
  | Frame
  | Box
  | Ring
  | Tick
  | Note
  | Picture

(** Where a mark goes, by other marks. *)
type relation =
  | From of string  (** [from the column of who acts]: a field naming it *)
  | To of string
  | Around  (** [around the arrows of the branch's steps] *)
  | Joins  (** [joins their two boxes] *)
  | Beneath  (** [beneath the arrow of the branch's step] *)
  | Its_ticks  (** [beside its ticks, outside the ring] *)

type showing = {
  property : property;
  term : term;
  from_zero : bool;
  levels : levels option;
  at : int;
}

(** Of branches: all, or by whether they have steps. *)
type which = All | With_steps | Without_steps

type each =
  | Each of string
  | Each_record
  | Each_item of string
  | Each_step
  | Each_unit of string * string  (** [each minute of each activity] *)
  | Each_thing of string * which  (** of a subject in another model *)

type place =
  | Last_point
  | Beside
  | Top
  | Above
  | Below
  | Within
  | Along
  | Corner
  | Foot
  | Centre

type element = {
  shape : shape;
  each : each option;
  order : (term * bool) option;  (** the term, and whether most comes first *)
  showings : showing list;
  says : term list;
  place : place option;
  title : bool;
  arranged : string list;  (** [left to right], [wrapping], [large] *)
  relations : (relation * int) list;
  children : element list;
  line : int;
}

type accepts =
  | Records
  | Ordered_field
  | Number_field
  | Any_field
  | Value_of of string  (** [a quarter]: one value of that field *)

type weight = Strong | Plain | Quiet
type argument = { name : string; given : string; at : int }

type subject =
  | Own of table list
  | That_of of string * int
  | Activity of string * string * int
      (** [activity NAME, of system NAME], in a .system file beside this one *)
  | No_subject

type response = {
  pressed : shape;
  state : string;
  takes : string;  (** the field of the pressed mark's record *)
  at : int;
}

type addition = {
  part : string;
  elements : element list;
  responses : response list;
  at : int;
}

type kind = Template | Visualization | Transformation

type state_kind =
  | A_value  (** [a quarter, at first Q4] *)
  | Maybe  (** [a position, if any] *)
  | A_range  (** [a range of positions, at first 1 to 10] *)
  | Yes_or_no  (** [yes or no, at first no] *)

type state_decl = {
  state : string;
  holds : string;  (** the field it holds values of; [""] for yes or no *)
  kind : state_kind;
  first : string;
  state_at : int;
}

type step = {
  step : string;
  given : (string * string * int) list;
      (** a view state and its new value, or a value of the step's own *)
  step_at : int;
}

type t = {
  kind : kind;
  name : string;
  file : string;
  line : int;
  parameters : (string * accepts * int) list;
  uses : (string * argument list * int) option;
  message : (string * int) option;
  subject : subject;
  elements : element list;
  emphasis : (shape * string option * weight * int) list;
      (** a mark by its value, or with [None] the others *)
  styles : (string * int) list;  (** wishes about looks *)
  no_guide : property list;
  states : state_decl list;
  steps : step list;
  controls : (string list * int) option;  (** [viewer can:] *)
  made : (string * string * int) option;  (** [from:] and [by:] *)
  intent : string option;
  tasks : (string * int) list;  (** [reader can:] *)
  takes : (string * int) option;  (** a transformation's [from:] *)
  gives : (string * int) option;  (** its [to:] *)
  kept : (string * int) list;
  left_out : (string * string * int) list;  (** what, and because *)
  must : (string * int) list;
  should : (string * int) list;
  parts : (string * string * argument list * int) list;
  additions : addition list;
  shared : (string * string list * int) list;
      (** a field by colour, in parts *)
  expect : Source.node list;
  refused : (string * string * string * int) list;  (** key, value, because *)
}

let property_name = function
  | Across -> "across"
  | Up -> "up"
  | Length -> "length"
  | Colour -> "colour"
  | Strength -> "strength"
  | Outline -> "outline"
  | Fill -> "fill"
  | Down -> "down"
  | Shape -> "shape"
  | Thickness -> "thickness"

(** The levels a property can show, in words. *)
let levels_of = function
  | Strength -> [ "full"; "faint" ]
  | Outline -> [ "heavy"; "thin" ]
  | Fill -> [ "filled"; "empty" ]
  | Shape -> [ "rounded"; "square" ]
  | Across | Up | Length | Colour | Down | Thickness -> []

let shape_name = function
  | Line -> "line"
  | Point -> "point"
  | Bar -> "bar"
  | Text -> "text"
  | Upright_line -> "upright line"
  | Cell -> "cell"
  | Panel -> "panel"
  | Source_elements -> "source's elements"
  | Column -> "column"
  | Arrow -> "arrow"
  | Frame -> "frame"
  | Box -> "box"
  | Ring -> "ring"
  | Tick -> "tick"
  | Note -> "note"
  | Picture -> "picture"

let shapes =
  [
    Line;
    Point;
    Bar;
    Text;
    Upright_line;
    Cell;
    Panel;
    Column;
    Arrow;
    Frame;
    Box;
    Ring;
    Tick;
    Note;
    Picture;
  ]

let shape_named s = List.find_opt (fun x -> shape_name x = s) shapes
let plural_name = function Box -> "boxes" | s -> shape_name s ^ "s"
let shapes_named s = List.find_opt (fun x -> plural_name x = s) shapes

let show = function
  | Word w -> w
  | Number f ->
      if Float.is_integer f then Printf.sprintf "%.0f" f
      else Printf.sprintf "%g" f

let get (r : record) f = List.assoc_opt f r

type problem = { file : string; line : int; text : string; reason : string }
(** What went wrong and where. [reason] is the bare cause, which a [because:] is
    compared with. *)
