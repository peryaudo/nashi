// SPDX-License-Identifier: Apache-2.0
// U22: the handler runs before the mutating call returns, on the same thread.
import Foundation
import ProbeKit

private func show(_ v: Any?) -> String {
    guard let v else { return "absent" }
    if v is NSNull { return "NSNull" }
    if let s = v as? String { return "string:" + s }
    if let i = v as? NSIndexSet {
        var out: [String] = []
        var x = i.firstIndex
        while x != NSNotFound {
            out.append(String(x))
            x = i.indexGreaterThanIndex(x)
        }
        return "indexes:[" + out.joined(separator: ",") + "]"
    }
    if let a = v as? NSArray {
        var out: [String] = []
        for n in 0..<a.count { out.append(show(a.object(at: n))) }
        return "array:[" + out.joined(separator: ",") + "]"
    }
    if let s = v as? NSSet {
        return "set:[" + s.allObjects.map { show($0) }.sorted().joined(separator: ",") + "]"
    }
    if let n = v as? NSNumber { return "number:\(n.intValue)" }
    return "other"
}

private func entries(_ change: [NSKeyValueChangeKey: Any]?) -> String {
    guard let change else { return "nil" }
    return change.map { "\($0.key.rawValue)=\(show($0.value))" }.sorted().joined(separator: ";")
}

private final class Log: @unchecked Sendable {
    var lines: [String] = []
}

private func describe<V>(_ c: NSKeyValueObservedChange<V>) -> String {
    let old: String
    if let o = c.oldValue { old = "some(\(show(o)))" } else { old = "nil" }
    let new: String
    if let n = c.newValue { new = "some(\(show(n)))" } else { new = "nil" }
    let idx = c.indexes.map { "[" + $0.map(String.init).joined(separator: ",") + "]" } ?? "nil"
    return "kind=\(c.kind.rawValue) old=\(old) new=\(new) indexes=\(idx) prior=\(c.isPrior)"
}

private final class Model: NSObject, @unchecked Sendable {
    @objc dynamic var value: Int = 1
    @objc dynamic var other: Int = 100
    @objc dynamic var name: String = "n"
    @objc dynamic var label: String? = nil
}

func probe_Foundation_KVO_u22_handler_synchronous(_ r: Recorder) {
    let m = Model()
    let log = Log()
    let thread = ObjectIdentifier(Thread.current)
    let token = m.observe(\.value) { _, _ in
        log.lines.append("handler same_thread=\(ObjectIdentifier(Thread.current) == thread)")
    }
    log.lines.append("before")
    m.value = 2
    log.lines.append("after")
    token.invalidate()
    r.record("log", log.lines)
}
