// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

enum PE_c3_raw_uint_max_E: UInt, CustomNSError {
    case max = 18446744073709551615
}

func probe_Foundation_NSError_c3_raw_uint_max(_ r: Recorder) {
    r.record("raw", String(PE_c3_raw_uint_max_E.max.rawValue))
    let code = PE_c3_raw_uint_max_E.max.errorCode
    r.record("code", code)
    r.record("bridged_code", (PE_c3_raw_uint_max_E.max as NSError).code)
}
