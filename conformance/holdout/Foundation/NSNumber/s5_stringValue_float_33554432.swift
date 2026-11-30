// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_s5_stringValue_float_33554432(_ r: Recorder) {
    r.record("stringValue", NSNumber(value: Float(33_554_432)).stringValue)
}
