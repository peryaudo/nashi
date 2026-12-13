// SPDX-License-Identifier: Apache-2.0
// N2/N6: superclass chain of a block that captures a variable.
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

func probe_Foundation_BlockClasses_n2_chain_capture(_ r: Recorder) {
    var n = 1
    let b: @convention(block) () -> Void = { n += 1 }
    let o = unsafeBitCast(b, to: AnyObject.self)
    r.record("chain", chainNames(o))
    r.record("n", n)
}
