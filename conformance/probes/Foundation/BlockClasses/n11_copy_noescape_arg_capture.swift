// SPDX-License-Identifier: Apache-2.0
// N11: chain of the copy of a capturing block received through a non-escaping block parameter, and copy identity.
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

private final class CopySink: NSObject {
    var seen: [String] = []
    var same = false
    @objc func inspect(_ o: AnyObject) {
        let c = (o as! NSObject).copy() as AnyObject
        seen = chainNames(c)
        same = c === o
    }
}

func probe_Foundation_BlockClasses_n11_copy_noescape_arg_capture(_ r: Recorder) {
    typealias Call = @convention(c) (AnyObject, Selector, @convention(block) () -> Void) -> Void
    let sink = CopySink()
    let sel = #selector(CopySink.inspect(_:))
    let call = unsafeBitCast(class_getMethodImplementation(CopySink.self, sel)!, to: Call.self)
    var n = 1
    call(sink, sel, { n += 1 })
    r.record("copyChain", sink.seen)
    r.record("same", sink.same)
    r.record("n", n)
}
