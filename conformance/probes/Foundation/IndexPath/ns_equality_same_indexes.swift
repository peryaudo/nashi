// SPDX-License-Identifier: Apache-2.0
// isEqual and == for equal indexes built differently.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_ns_equality_same_indexes(_ r: Recorder) {
    let a = NSIndexPath(index: 1)
    let b = NSIndexPath(indexes: [1], length: 1)
    let c = [1] as IndexPath as NSIndexPath
    r.record("a.isEqual(b)", a.isEqual(b))
    r.record("a==b", a == b)
    r.record("a.isEqual(c)", a.isEqual(c))
    r.record("b==c", b == c)
    r.record("hashEqual", a.hash == b.hash && b.hash == c.hash)
}
