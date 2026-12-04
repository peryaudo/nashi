// SPDX-License-Identifier: Apache-2.0
// C1: whether each of the three NSCoder error codes lies between NSCoderErrorMinimum and
// NSCoderErrorMaximum.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_c1_error_code_ranges(_ r: Recorder) {
    let range = NSCoderErrorMinimum...NSCoderErrorMaximum
    r.record("read_corrupt_in_range", range.contains(NSCoderReadCorruptError))
    r.record("value_not_found_in_range", range.contains(NSCoderValueNotFoundError))
    r.record("invalid_value_in_range", range.contains(NSCoderInvalidValueError))
}
