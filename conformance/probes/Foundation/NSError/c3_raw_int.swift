// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

enum PE_c3_raw_int_E: Int, CustomNSError {
    case p = 10, n = -20
}

func probe_Foundation_NSError_c3_raw_int(_ r: Recorder) {
    let values: [PE_c3_raw_int_E] = [.p, .n]
    r.record("raw", values.map { String(describing: $0.rawValue) })
    r.record("codes", values.map { $0.errorCode })
    r.record("bridged_codes", values.map { ($0 as NSError).code })
}
