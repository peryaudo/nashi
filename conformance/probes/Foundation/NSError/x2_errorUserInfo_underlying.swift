// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

enum PE_x2_errorUserInfo_underlying_E: CustomNSError {
    case a
    var errorUserInfo: [String: Any] { [NSUnderlyingErrorKey: NSError(domain: "probe.NSError.x2_errorUserInfo_underlying", code: 5)] }
}

func probe_Foundation_NSError_x2_errorUserInfo_underlying(_ r: Recorder) {
    let n = PE_x2_errorUserInfo_underlying_E.a as NSError
    let list = n.underlyingErrors
    r.record("count", list.count)
    r.record("codes", list.map { ($0 as NSError).code })
}
