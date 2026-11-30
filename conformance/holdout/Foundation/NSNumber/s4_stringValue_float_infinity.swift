// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_s4_stringValue_float_infinity(_ r: Recorder) {
    r.record("stringValue", NSNumber(value: Float.infinity).stringValue)
}
