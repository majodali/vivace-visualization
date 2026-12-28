(** The pictures this version can draw, by the name of what is in each. Each is
    a drawing in lines, in a square of 48, as SVG that takes its colour and
    thickness from what is around it. *)

let all =
  [
    ( "speech bubbles",
      {|<path d="M7 8 H29 Q33 8 33 12 V21 Q33 25 29 25 H17 L10 31 V25 H7 Q3 25 3 21 V12 Q3 8 7 8 Z"/><path d="M38 18 H41 Q45 18 45 22 V32 Q45 36 41 36 V42 L34 36 H23 Q19 36 19 32 V30"/><path d="M10 14 H26 M10 19 H21"/>|}
    );
    ( "magnifier",
      {|<circle cx="20" cy="20" r="13"/><path d="M30 30 L43 43"/><path d="M12 20 Q12 12 20 12"/>|}
    );
    ( "spanner",
      {|<path d="M41 12 A11 11 0 0 1 27 25 L13 41 Q10 44 7 41 Q4 38 7 35 L23 21 A11 11 0 0 1 36 7 L30 13 L31 17 L35 18 Z"/>|}
    );
    ( "bicycle",
      {|<circle cx="11" cy="31" r="8.5"/><circle cx="37" cy="31" r="8.5"/><path d="M11 31 L18 17 H32 L22 31 Z M22 31 L17 13 M13 13 H21 M37 31 L31 12 H36"/>|}
    );
    ( "pencil",
      {|<path d="M6 42 L9 31 L33 7 Q36 4 39 7 L41 9 Q44 12 41 15 L17 39 Z M9 31 L17 39 M29 11 L37 19"/>|}
    );
  ]
