// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_s2_stringValue_int16_min(_ r: Recorder) {
    r.record("stringValue", NSNumber(value: Int16.min).stringValue)
}
