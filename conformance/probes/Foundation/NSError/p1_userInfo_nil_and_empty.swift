// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_p1_userInfo_nil_and_empty(_ r: Recorder) {
    let none = NSError(domain: "probe.NSError.p1_userInfo_nil_and_empty", code: 1, userInfo: nil)
    let empty = NSError(domain: "probe.NSError.p1_userInfo_nil_and_empty", code: 1, userInfo: [:])
    r.record("nil_count", none.userInfo.count)
    r.record("empty_count", empty.userInfo.count)
    r.record("equal", none == empty)
}
