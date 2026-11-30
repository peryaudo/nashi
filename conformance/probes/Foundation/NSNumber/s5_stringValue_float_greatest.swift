// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_s5_stringValue_float_greatest(_ r: Recorder) {
    r.record("stringValue", NSNumber(value: Float.greatestFiniteMagnitude).stringValue)
}
