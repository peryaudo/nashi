// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_q3_copy_userInfo_keys(_ r: Recorder) {
    let e = NSError(domain: "probe.NSError.q3_copy_userInfo_keys", code: 5, userInfo: ["x": 2, "y": "three", "z": [1]])
    let copy = e.copy() as AnyObject
    r.record("identical", copy === e)
    let n = copy as? NSError
    r.record("is_NSError", n != nil)
    r.record("equal", n.map { $0 == e } ?? false)
    r.record("keys", n?.userInfo.keys.sorted() ?? [])
}
