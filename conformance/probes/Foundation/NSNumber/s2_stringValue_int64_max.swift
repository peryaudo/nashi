// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_s2_stringValue_int64_max(_ r: Recorder) {
    r.record("stringValue", NSNumber(value: Int64.max).stringValue)
}
