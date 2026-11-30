// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_s3_stringValue_double_sum_0_7_0_1(_ r: Recorder) {
    r.record("stringValue", NSNumber(value: Double(0.7) + 0.1).stringValue)
}
