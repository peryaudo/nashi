// SPDX-License-Identifier: Apache-2.0
// N4: whether the copy of a block that captures nothing is the same object.
import Foundation
import ProbeKit

func probe_Foundation_BlockClasses_n4_identity_copy_nocapture(_ r: Recorder) {
    let b: @convention(block) () -> Void = { }
    let o = unsafeBitCast(b, to: AnyObject.self)
    let c = (o as! NSObject).copy() as AnyObject
    r.record("same", c === o)
}
