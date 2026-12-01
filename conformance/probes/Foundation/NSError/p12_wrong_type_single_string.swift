// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_p12_wrong_type_single_string(_ r: Recorder) {
    let e = NSError(domain: "probe.NSError.p12_wrong_type_single_string", code: 12, userInfo: [NSUnderlyingErrorKey: "not an error"])
    r.record("userInfo_count", e.userInfo.count)
    r.record("count", e.underlyingErrors.count)
}
