// SPDX-License-Identifier: Apache-2.0
// An optional property between two values through observe.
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

private func wrap(_ v: String??) -> String {
    guard let v else { return "nil" }
    guard let s = v else { return "some(nil)" }
    return "some(\(s))"
}

private func describe(_ c: NSKeyValueObservedChange<String?>) -> String {
    "kind=\(c.kind.rawValue) old=\(wrap(c.oldValue)) new=\(wrap(c.newValue)) prior=\(c.isPrior)"
}

private final class Model: NSObject, @unchecked Sendable {
    @objc dynamic var value: Int = 1
    @objc dynamic var other: Int = 100
    @objc dynamic var name: String = "n"
    @objc dynamic var label: String? = nil
}

func probe_Foundation_KVO_u20_observe_optional_between_values_other(_ r: Recorder) {
    let m = Model()
    m.label = "c"
    let log = Log()
    let token = m.observe(\.label, options: [.initial, .old, .new]) { _, change in
        log.lines.append(describe(change))
    }
    m.label = "d"
    m.label = nil
    token.invalidate()
    r.record("log", log.lines)
}
