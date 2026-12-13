# Holdout coverage (Foundation/NSCoding)

Each holdout probe observes a behavior that a public probe also observes with other inputs (R60).

- `x8_version_archiver_other`, `x8_version_unarchiver_other` (class `NSNumber`): public `x8_version_archiver`, `x8_version_unarchiver`, `x8_version_archiver_classes`, `x8_version_unarchiver_classes`.
- `y10_archive_measurement_other` (kilometers): public `y10_archive_measurement` (meters), `y10_archive_measurement_mass` (grams).
- `y10_archive_string_other`, `y10a_calls_string_other` (non-ASCII text): public `y10_archive_string_nonascii`, `y10a_calls_string_nonascii`, besides the ASCII `y10_archive_string`, `y10a_calls_string`.
- `y10_archive_unit_other` (millimeters): public `y10_archive_unit_kilometers`, `y10_archive_unit_centimeters`, `y10_archive_unit_miles` and the other `y10_archive_unit_*` probes.
- `y19_d_counted_other` (multiplicity of one million): public `y19_d_counted_int32_max`, `y19_d_counted_uint32_max` and the other `y19_d_counted_*` probes.
- `y18_f_set_unkeyed_init_only_other` (member "b"): public `y18_f_set_unkeyed_init_only`, `y18_f_mutable_set_unkeyed_init_only`, `y18_f_counted_set_unkeyed_init_only`.
- every other `*_other` holdout probe: the public probe of the same name without the `_other` suffix.

## Ended the process

- `s11_g_read_then_false_other` (discarded): on an `NSKeyedUnarchiver` from
  `init(forReadingFrom:)`, `decodeObject(of: NSString.self, forKey:)` of the archived string "s",
  then `requiresSecureCoding = false`. The host ended with
  `NSInvalidUnarchiveOperationException` (unarchiver has started; cannot change secure coding
  state; result 001797180497428-69ba7a34). Precondition: the receiver has not started decoding
  when its secure coding state is changed. No holdout probe observes the ending itself.
- `s11_i_read_then_true_other` (discarded): on an `NSKeyedUnarchiver` from
  `init(forReadingFrom:)`, `decodeObject(of: NSString.self, forKey:)` of the archived string "s",
  then `requiresSecureCoding = true` (the value it already has). The host ended with the same
  exception (result 001797180613433-2756a576). Precondition: the property is not assigned, with
  any value, after the receiver has started decoding. No holdout probe observes this ending
  either.
- `s11_k_with_read_flag_other` (a string read through `init(forReadingWith:)`): public
  `s11_k_with_read_flag`.
