// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_p14_reads_leave_userInfo_other(_ r: Recorder) {
    let e = NSError(domain: "probe.NSError.p14_reads_leave_userInfo_other", code: -14, userInfo: ["own.a": 1, "own.b": "two"])
    r.record("before", e.userInfo.keys.sorted())
    _ = e.helpAnchor
    _ = e.underlyingErrors
    _ = e.recoveryAttempter
    _ = e.localizedRecoveryOptions
    _ = e.localizedRecoverySuggestion
    _ = e.localizedFailureReason
    _ = e.localizedDescription
    r.record("after", e.userInfo.keys.sorted())
}
