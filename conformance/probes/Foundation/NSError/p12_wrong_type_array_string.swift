// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_p12_wrong_type_array_string(_ r: Recorder) {
    let inner = NSError(domain: "probe.NSError.p12_wrong_type_array_string", code: 2)
    let e = NSError(domain: "probe.NSError.p12_wrong_type_array_string", code: 12, userInfo: [NSMultipleUnderlyingErrorsKey: [inner, "not an error"] as [Any]])
    r.record("userInfo_count", e.userInfo.count)
    r.record("count", e.underlyingErrors.count)
}
