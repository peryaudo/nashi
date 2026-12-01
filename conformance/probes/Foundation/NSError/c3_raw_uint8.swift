// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

enum PE_c3_raw_uint8_E: UInt8, CustomNSError {
    case z = 0, m = 255
}

func probe_Foundation_NSError_c3_raw_uint8(_ r: Recorder) {
    let values: [PE_c3_raw_uint8_E] = [.z, .m]
    r.record("raw", values.map { String(describing: $0.rawValue) })
    r.record("codes", values.map { $0.errorCode })
    r.record("bridged_codes", values.map { ($0 as NSError).code })
}
