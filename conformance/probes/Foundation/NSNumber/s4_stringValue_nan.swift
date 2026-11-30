// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_s4_stringValue_nan(_ r: Recorder) {
    r.record("stringValue", NSNumber(value: Double.nan).stringValue)
}
