// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_a11_decimalValue_float_0_1(_ r: Recorder) {
    r.record("value", NSNumber(value: Float(0.1)).decimalValue.description)
}
