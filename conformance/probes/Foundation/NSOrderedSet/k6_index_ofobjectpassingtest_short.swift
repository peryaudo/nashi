// SPDX-License-Identifier: Apache-2.0
// K: whether s.index(ofObjectPassingTest:) is accepted (it matches two entries).
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_k6_index_ofobjectpassingtest_short(_ r: Recorder) {
    let f: () -> Void = {
        let s = NSOrderedSet()
        _ = s.index(ofObjectPassingTest: { (_: Any, _: Int, _: UnsafeMutablePointer<ObjCBool>) -> Bool in false })
    }
    _ = f
    r.record("compiled", true)
}
