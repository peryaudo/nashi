// SPDX-License-Identifier: Apache-2.0
// N1 with another signature: superclass chain of a block without captures that returns a value.
import Foundation
import ProbeKit

func probe_Foundation_BlockClasses_n1_chain_nocapture_other(_ r: Recorder) {
    let b: @convention(block) () -> Int = { 7 }
    var c: AnyClass = type(of: unsafeBitCast(b, to: AnyObject.self))
    var out = [NSStringFromClass(c)]
    while true {
        guard let t = c as? NSObject.Type else { out.append("<not NSObject>"); break }
        guard let s = t.superclass() else { break }
        out.append(NSStringFromClass(s))
        c = s
    }
    r.record("chain", out)
    r.record("call", b())
}
