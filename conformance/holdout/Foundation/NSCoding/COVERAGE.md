# Holdout coverage (Foundation/NSCoding)

Each holdout probe observes a behavior that a public probe also observes with other inputs (R60).

- `x8_version_archiver_other`, `x8_version_unarchiver_other` (class `NSNumber`): public `x8_version_archiver`, `x8_version_unarchiver`, `x8_version_archiver_classes`, `x8_version_unarchiver_classes`.
- `y10_archive_measurement_other` (kilometers): public `y10_archive_measurement` (meters), `y10_archive_measurement_mass` (grams).
- `y10_archive_string_other`, `y10a_calls_string_other` (non-ASCII text): public `y10_archive_string_nonascii`, `y10a_calls_string_nonascii`, besides the ASCII `y10_archive_string`, `y10a_calls_string`.
- every other `*_other` holdout probe: the public probe of the same name without the `_other` suffix.
