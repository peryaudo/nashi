// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_s2_stringValue_uint64_two_pow63(_ r: Recorder) {
    r.record("stringValue", NSNumber(value: UInt64(1) << 63).stringValue)
}
