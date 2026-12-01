// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_p14_reads_leave_userInfo(_ r: Recorder) {
    let e = NSError(domain: "probe.NSError.p14_reads_leave_userInfo", code: 14, userInfo: ["own.key": "v"])
    r.record("before", e.userInfo.keys.sorted())
    _ = e.localizedDescription
    _ = e.localizedFailureReason
    _ = e.localizedRecoverySuggestion
    _ = e.localizedRecoveryOptions
    _ = e.recoveryAttempter
    _ = e.helpAnchor
    _ = e.underlyingErrors
    r.record("after", e.userInfo.keys.sorted())
}
