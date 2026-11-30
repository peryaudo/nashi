// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_a11_decimalValue_double_third(_ r: Recorder) {
    r.record("value", NSNumber(value: Double(1.0) / 3.0).decimalValue.description)
}
