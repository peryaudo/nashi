// SPDX-License-Identifier: Apache-2.0
// N8: superclass chain of a block made from a global function reference, and of its copy.
import Foundation
import ProbeKit

private func blockGlobalTarget() {}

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

func probe_Foundation_BlockClasses_n8_chain_global_function(_ r: Recorder) {
    let b: @convention(block) () -> Void = blockGlobalTarget
    let o = unsafeBitCast(b, to: AnyObject.self)
    let before = chainNames(o)
    let c = (o as! NSObject).copy() as AnyObject
    r.record("chain", before)
    r.record("copyChain", chainNames(c))
    r.record("same", c === o)
}
