// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_s3_stringValue_double_1e_minus4(_ r: Recorder) {
    r.record("stringValue", NSNumber(value: Double(0.0001)).stringValue)
}
