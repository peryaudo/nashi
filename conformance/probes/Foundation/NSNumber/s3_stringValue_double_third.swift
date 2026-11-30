// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_s3_stringValue_double_third(_ r: Recorder) {
    r.record("stringValue", NSNumber(value: Double(1) / 3).stringValue)
}
