// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_q3_copy_with_userInfo(_ r: Recorder) {
    let e = NSError(domain: "probe.NSError.q3_copy_with_userInfo", code: 3, userInfo: ["a": 1, "b": "two"])
    let copy = e.copy() as AnyObject
    r.record("identical", copy === e)
    let n = copy as? NSError
    r.record("is_NSError", n != nil)
    r.record("equal", n.map { $0 == e } ?? false)
    r.record("domain_matches", n?.domain == "probe.NSError.q3_copy_with_userInfo")
    r.record("code", n?.code ?? 0)
    r.record("keys", n?.userInfo.keys.sorted() ?? [])
}
