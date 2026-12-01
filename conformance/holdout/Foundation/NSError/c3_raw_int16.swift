// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

enum PE_c3_raw_int16_E: Int16, CustomNSError {
    case m = -32768, p = 32767
}

func probe_Foundation_NSError_c3_raw_int16(_ r: Recorder) {
    let values: [PE_c3_raw_int16_E] = [.m, .p]
    r.record("raw", values.map { String(describing: $0.rawValue) })
    r.record("codes", values.map { $0.errorCode })
    r.record("bridged_codes", values.map { ($0 as NSError).code })
}
