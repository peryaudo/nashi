// SPDX-License-Identifier: Apache-2.0
// N3: a copy of a copy of a capturing block: identity with the first copy.
import Foundation
import ProbeKit

func probe_Foundation_BlockClasses_n6_copy_of_copy(_ r: Recorder) {
    var n = 1
    let b: @convention(block) () -> Void = { n += 1 }
    let o = unsafeBitCast(b, to: AnyObject.self)
    let c = (o as! NSObject).copy() as AnyObject
    let c2 = (c as! NSObject).copy() as AnyObject
    r.record("same_as_first_copy", c2 === c)
    r.record("n", n)
}
