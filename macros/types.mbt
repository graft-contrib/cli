///|
priv enum FieldValueKind {
  ValString
  ValInt
  ValInt64
  ValDouble
  ValBool
  ValOptString
  ValOptInt
  ValOptInt64
  ValOptDouble
  ValArrayString
  ValArrayInt
  ValArrayInt64
  ValArrayDouble
}

///|
fn field_value_kind_from_ty(ty : @elab.Ty) -> FieldValueKind? {
  match ty {
    Prim(String) => Some(ValString)
    Prim(Int) => Some(ValInt)
    Prim(Int64) => Some(ValInt64)
    Prim(Double) => Some(ValDouble)
    Prim(Bool) => Some(ValBool)
    Option(inner) =>
      match inner {
        Prim(String) => Some(ValOptString)
        Prim(Int) => Some(ValOptInt)
        Prim(Int64) => Some(ValOptInt64)
        Prim(Double) => Some(ValOptDouble)
        Named(tref, []) =>
          match tref.name {
            "String" => Some(ValOptString)
            "Int" | "Int32" => Some(ValOptInt)
            "Int64" => Some(ValOptInt64)
            "Double" => Some(ValOptDouble)
            _ => None
          }
        _ => None
      }
    Named(tref, []) =>
      match tref.name {
        "String" => Some(ValString)
        "Int" | "Int32" => Some(ValInt)
        "Int64" => Some(ValInt64)
        "Double" => Some(ValDouble)
        "Bool" => Some(ValBool)
        _ => None
      }
    Named(tref, [inner]) =>
      match tref.name {
        "Option" =>
          match inner {
            Prim(String) => Some(ValOptString)
            Prim(Int) => Some(ValOptInt)
            Prim(Int64) => Some(ValOptInt64)
            Prim(Double) => Some(ValOptDouble)
            Named(itref, []) =>
              match itref.name {
                "String" => Some(ValOptString)
                "Int" | "Int32" => Some(ValOptInt)
                "Int64" => Some(ValOptInt64)
                "Double" => Some(ValOptDouble)
                _ => None
              }
            _ => None
          }
        "Array" =>
          match inner {
            Prim(String) => Some(ValArrayString)
            Prim(Int) => Some(ValArrayInt)
            Prim(Int64) => Some(ValArrayInt64)
            Prim(Double) => Some(ValArrayDouble)
            Named(itref, []) =>
              match itref.name {
                "String" => Some(ValArrayString)
                "Int" | "Int32" => Some(ValArrayInt)
                "Int64" => Some(ValArrayInt64)
                "Double" => Some(ValArrayDouble)
                _ => None
              }
            _ => None
          }
        _ => None
      }
    _ => None
  }
}

///|
/// Converts `snake_case` or `PascalCase` into `kebab-case` for default CLI names.
fn to_kebab_case(s : String) -> String {
  let buf = StringBuilder()
  let len = s.length()
  for i in 0..<len {
    let cu = s.code_unit_at(i).to_int()
    if cu == 0x5f {
      buf.write_char('-')
    } else if cu >= 0x41 && cu <= 0x5a {
      if i > 0 {
        let prev = s.code_unit_at(i - 1).to_int()
        if prev != 0x5f && prev != 0x2d && !(prev >= 0x41 && prev <= 0x5a) {
          buf.write_char('-')
        }
      }
      buf.write_char((cu + 32).unsafe_to_char())
    } else {
      buf.write_char(cu.unsafe_to_char())
    }
  }
  buf.to_string()
}

///|
fn is_valid_double_str(raw : String) -> Bool {
  let s = raw.trim().to_owned()
  let len = s.length()
  if len == 0 {
    return false
  }
  let mut i : Int32 = 0
  let first = s.code_unit_at(0).to_int()
  if first == 0x2d || first == 0x2b {
    i = 1
  }
  let mut saw_digit = false
  let mut saw_dot = false
  while i < len {
    let cu = s.code_unit_at(i).to_int()
    if cu >= 0x30 && cu <= 0x39 {
      saw_digit = true
      i = i + 1
    } else if cu == 0x2e && !saw_dot {
      saw_dot = true
      i = i + 1
    } else if (cu == 0x65 || cu == 0x45) && saw_digit {
      i = i + 1
      if i < len {
        let sign = s.code_unit_at(i).to_int()
        if sign == 0x2d || sign == 0x2b {
          i = i + 1
        }
      }
      let mut saw_exp_digit = false
      while i < len {
        let ecu = s.code_unit_at(i).to_int()
        if ecu >= 0x30 && ecu <= 0x39 {
          saw_exp_digit = true
          i = i + 1
        } else {
          return false
        }
      }
      return saw_exp_digit
    } else {
      return false
    }
  }
  saw_digit
}

///|
/// Converts a CLI option/arg name into an uppercase placeholder (e.g. `max-workers` -> `MAX_WORKERS`).
fn to_upper_placeholder(s : String) -> String {
  let buf = StringBuilder()
  for i in 0..<s.length() {
    let cu = s.code_unit_at(i).to_int()
    if cu == 0x2d {
      buf.write_char('_')
    } else if cu >= 0x61 && cu <= 0x7a {
      buf.write_char((cu - 32).unsafe_to_char())
    } else {
      buf.write_char(cu.unsafe_to_char())
    }
  }
  buf.to_string()
}
