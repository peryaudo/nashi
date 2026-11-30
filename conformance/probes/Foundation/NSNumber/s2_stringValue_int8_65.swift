// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_s2_stringValue_int8_65(_ r: Recorder) {
    r.record("stringValue", NSNumber(value: Int8(65)).stringValue)
}
