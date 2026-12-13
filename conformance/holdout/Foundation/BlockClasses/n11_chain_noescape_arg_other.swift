// SPDX-License-Identifier: Apache-2.0
// N11 with another signature: chain of a capturing block with a parameter received through a non-escaping block parameter.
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

private final class OtherSink: NSObject {
    var seen: [String] = []
    @objc func inspect(_ o: AnyObject) {
        seen = chainNames(o)
    }
}

func probe_Foundation_BlockClasses_n11_chain_noescape_arg_other(_ r: Recorder) {
    typealias Call = @convention(c) (AnyObject, Selector, @convention(block) (Int) -> Void) -> Void
    let sink = OtherSink()
    let sel = #selector(OtherSink.inspect(_:))
    let call = unsafeBitCast(class_getMethodImplementation(OtherSink.self, sel)!, to: Call.self)
    var t = 0
    call(sink, sel, { t += $0 })
    r.record("chain", sink.seen)
    r.record("t", t)
}
