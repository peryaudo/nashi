// SPDX-License-Identifier: Apache-2.0
// C1: the values of the five NSCoder error-code constants.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_c1_error_code_values(_ r: Recorder) {
    r.record("minimum", NSCoderErrorMinimum)
    r.record("maximum", NSCoderErrorMaximum)
    r.record("read_corrupt", NSCoderReadCorruptError)
    r.record("value_not_found", NSCoderValueNotFoundError)
    r.record("invalid_value", NSCoderInvalidValueError)
}
