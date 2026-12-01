// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_p13_attempter_string(_ r: Recorder) {
    let e = NSError(domain: "probe.NSError.p13_attempter_string", code: 13, userInfo: [NSRecoveryAttempterErrorKey: "P13-STRING"])
    let read = e.recoveryAttempter
    r.record("is_nil", read == nil)
    r.record("as_string", read as? String ?? "<not a String>")
}
