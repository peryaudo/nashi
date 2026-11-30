// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_s3_stringValue_double_pi(_ r: Recorder) {
    r.record("stringValue", NSNumber(value: Double.pi).stringValue)
}
