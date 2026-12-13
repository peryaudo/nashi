// SPDX-License-Identifier: Apache-2.0
// N8: class and chain of a block literal without captures stored in a file-scope constant, before any copy.
import Foundation
import ProbeKit

nonisolated(unsafe) private let blockFileScope: @convention(block) () -> Void = {}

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

func probe_Foundation_BlockClasses_n8_filescope_literal(_ r: Recorder) {
    let o = unsafeBitCast(blockFileScope, to: AnyObject.self)
    r.record("chain", chainNames(o))
    let c = (o as! NSObject).copy() as AnyObject
    r.record("same", c === o)
}
