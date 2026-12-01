// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

enum PE_c3_raw_int8_E: Int8, CustomNSError {
    case m = -128
}

func probe_Foundation_NSError_c3_raw_int8(_ r: Recorder) {
    let values: [PE_c3_raw_int8_E] = [.m]
    r.record("raw", values.map { String(describing: $0.rawValue) })
    r.record("codes", values.map { $0.errorCode })
    r.record("bridged_codes", values.map { ($0 as NSError).code })
}
