// SPDX-License-Identifier: Apache-2.0
// U24/S6: a customizing class observed by string.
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

private final class Obs: NSObject {
    var log: [String] = []
    var expected: AnyObject?
    var contexts: [(String, UnsafeMutableRawPointer)] = []

    func makeContext(_ name: String) -> UnsafeMutableRawPointer {
        let p = UnsafeMutableRawPointer.allocate(byteCount: 1, alignment: 1)
        contexts.append((name, p))
        return p
    }

    override func observeValue(forKeyPath keyPath: String?, of object: Any?, change: [NSKeyValueChangeKey: Any]?, context: UnsafeMutableRawPointer?) {
        var name = "nil"
        if let context { name = contexts.first { $0.1 == context }?.0 ?? "unknown" }
        let same = expected.map { (object as AnyObject) === $0 } ?? false
        log.append("\(keyPath ?? "nil") same=\(same) ctx=\(name) {\(entries(change))}")
    }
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

func probe_Foundation_KVO_u24_customization_string(_ r: Recorder) {
    let m = Custom()
    let o = Obs()
    o.expected = m
    m.addObserver(o, forKeyPath: "value", options: [.new], context: nil)
    m.value = 2
    m.removeObserver(o, forKeyPath: "value")
    r.record("log", o.log)
    r.record("auto_consulted", Custom.autoCalls > 0)
}
