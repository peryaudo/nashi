// SPDX-License-Identifier: Apache-2.0
// C1: as the public probe c1_error_code_values, as differences between the constants.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_c1_error_code_values_other(_ r: Recorder) {
    r.record("span", NSCoderErrorMaximum - NSCoderErrorMinimum)
    r.record("read_corrupt_above_min", NSCoderReadCorruptError - NSCoderErrorMinimum)
    r.record("value_not_found_above_min", NSCoderValueNotFoundError - NSCoderErrorMinimum)
    r.record("invalid_value_above_min", NSCoderInvalidValueError - NSCoderErrorMinimum)
}
