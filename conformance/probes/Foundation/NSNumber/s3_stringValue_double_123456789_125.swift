// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_s3_stringValue_double_123456789_125(_ r: Recorder) {
    r.record("stringValue", NSNumber(value: Double(123456789.125)).stringValue)
}
