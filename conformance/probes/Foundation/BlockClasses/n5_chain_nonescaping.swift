// SPDX-License-Identifier: Apache-2.0
// N5/N6: superclass chain of a capturing block read inside a non-escaping call.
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

func probe_Foundation_BlockClasses_n5_chain_nonescaping(_ r: Recorder) {
    var n = 1
    func f(_ g: @convention(block) () -> Void) -> [String] {
        withoutActuallyEscaping(g) { e in
            chainNames(unsafeBitCast(e, to: AnyObject.self))
        }
    }
    r.record("chain", f { n += 1 })
    r.record("n", n)
}
