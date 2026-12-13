# Holdout notes: Foundation/Measurement

## Ended the process: symbol of a unit read with a numeric NS.symbol

Oracle result `001797202436734-d03bf066`. `unit_coder_number_symbol_read_twin` ended the
oracle host's process and is discarded.

- Call: the `symbol` getter of `Unit`.
- Object and state: a `UnitMass` returned by the secure unarchiver from a keyed archive whose
  `NS.symbol` is an `NSNumber` (probe inputs: -40 and 0.125 after a string control), with a
  linear converter of coefficient 12.5 and an integer specifier.
- Failure: uncaught `NSInvalidArgumentException`; the number does not respond to `length`.
- Precondition: the archived `NS.symbol` of a unit whose `symbol` is read is a string.
- One step short: `unit_coder_number_symbol_unread_twin` (the same unit, converter only) and
  `unit_coder_number_symbol_rearchive_twin` (archived again).
- Nearest other inputs: `unit_coder_number_text_symbol_read_twin` (strings spelling numbers).
