// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_a11_decimalValue_double_1e20(_ r: Recorder) {
    r.record("value", NSNumber(value: Double(1e20)).decimalValue.description)
}
