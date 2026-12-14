// SPDX-License-Identifier: Apache-2.0
// U24/S6: a customizing class observed through observe.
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

private final class Custom: NSObject, NSKeyValueObservingCustomization, @unchecked Sendable {
    nonisolated(unsafe) static var autoCalls = 0
    nonisolated(unsafe) static var pathCalls = 0
    @objc dynamic var value: Int = 1
    @objc dynamic var source: Int = 10
    @objc var doubled: Int { source * 2 }
    static func automaticallyNotifiesObservers(for key: AnyKeyPath) -> Bool {
        autoCalls += 1
        return key != \Custom.value
    }
    static func keyPathsAffectingValue(for key: AnyKeyPath) -> Set<AnyKeyPath> {
        pathCalls += 1
        return key == \Custom.doubled ? [\Custom.source] : []
    }
}

func probe_Foundation_KVO_u24_customization_observe(_ r: Recorder) {
    let m = Custom()
    let log = Log()
    let token = m.observe(\.value, options: [.new]) { _, c in log.lines.append("new \(c.newValue ?? -1)") }
    m.value = 2
    log.lines.append("manual")
    m.willChangeValue(for: \.value)
    m.value = 3
    m.didChangeValue(for: \.value)
    token.invalidate()
    r.record("log", log.lines)
    r.record("auto_consulted", Custom.autoCalls > 0)
}
