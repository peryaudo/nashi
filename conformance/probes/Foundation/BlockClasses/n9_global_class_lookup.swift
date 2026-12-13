// SPDX-License-Identifier: Apache-2.0
// N9: registration of the global block class, looked up by name; complete superclass chain if present.
import Foundation
import ProbeKit

private func chainNames(_ start: AnyClass) -> [String] {
    var out: [String] = []
    var c: AnyClass = start
    out.append(NSStringFromClass(c))
    while true {
        guard let t = c as? NSObject.Type else { out.append("<not NSObject>"); break }
        guard let s = t.superclass() else { break }
        out.append(NSStringFromClass(s))
        c = s
    }
    return out
}

func probe_Foundation_BlockClasses_n9_global_class_lookup(_ r: Recorder) {
    let k: AnyClass? = NSClassFromString("__NSGlobalBlock__")
    r.record("registered", k != nil)
    if let k = k { r.record("chain", chainNames(k)) }
}
