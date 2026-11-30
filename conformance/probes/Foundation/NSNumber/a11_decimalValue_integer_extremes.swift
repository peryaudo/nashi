// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_a11_decimalValue_integer_extremes(_ r: Recorder) {
    r.record("uint64Max", NSNumber(value: UInt64.max).decimalValue.description)
    r.record("int64Min", NSNumber(value: Int64.min).decimalValue.description)
}
