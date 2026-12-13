// SPDX-License-Identifier: Apache-2.0
// N11: chain of a capturing block received through a non-escaping block parameter, before any copy.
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

private final class CaptureSink: NSObject {
    var seen: [String] = []
    @objc func inspect(_ o: AnyObject) {
        seen = chainNames(o)
    }
}

func probe_Foundation_BlockClasses_n11_chain_noescape_arg_capture(_ r: Recorder) {
    typealias Call = @convention(c) (AnyObject, Selector, @convention(block) () -> Void) -> Void
    let sink = CaptureSink()
    let sel = #selector(CaptureSink.inspect(_:))
    let call = unsafeBitCast(class_getMethodImplementation(CaptureSink.self, sel)!, to: Call.self)
    var n = 1
    call(sink, sel, { n += 1 })
    r.record("chain", sink.seen)
    r.record("n", n)
}
