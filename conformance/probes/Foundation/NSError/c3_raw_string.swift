// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

enum PE_c3_raw_string_E: String, CustomNSError {
    case a = "x", b = "y"
}

func probe_Foundation_NSError_c3_raw_string(_ r: Recorder) {
    let values: [PE_c3_raw_string_E] = [.a, .b]
    r.record("raw", values.map { String(describing: $0.rawValue) })
    r.record("codes", values.map { $0.errorCode })
    r.record("bridged_codes", values.map { ($0 as NSError).code })
}
