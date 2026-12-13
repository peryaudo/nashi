// SPDX-License-Identifier: Apache-2.0
// N4/N6: superclass chain of a copy of a block that captures nothing.
import Foundation
import ProbeKit

private func chainNames(_ o: AnyObject) -> [String] {
    var out: [String] = []
    var c: AnyClass = type(of: o)
    out.append(NSStringFromClass(c))
    while true {
        guard let t = c as? NSObject.Type else { out.append("<not NSObject>"); break }
        guard let s = t.superclass() else { break }
        out.append(NSStringFromClass(s))
        c = s
    }
    return out
}

func probe_Foundation_BlockClasses_n4_chain_copy_nocapture(_ r: Recorder) {
    let b: @convention(block) () -> Void = { }
    let o = unsafeBitCast(b, to: AnyObject.self)
    let c = (o as! NSObject).copy() as AnyObject
    r.record("chain", chainNames(c))
}
