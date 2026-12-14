// SPDX-License-Identifier: Apache-2.0
// U18/A8: the class of an object once it is observed.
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

@objc(NashiKVOClassProbe) private final class Probe: NSObject {
    @objc dynamic var value: Int = 0
}

func probe_Foundation_KVO_u18_class_after_observe(_ r: Recorder) {
    let m = Probe()
    let o = Obs()
    let beforeName = NSStringFromClass(type(of: m))
    let beforeClass: AnyClass? = object_getClass(m)
    m.addObserver(o, forKeyPath: "value", options: [], context: nil)
    r.record("type_before", beforeName)
    r.record("type_after", NSStringFromClass(type(of: m)))
    r.record("isa_changed", object_getClass(m) != beforeClass)
    r.record("is_kind", m.isKind(of: Probe.self))
    r.record("is_member", m.isMember(of: Probe.self))
    m.removeObserver(o, forKeyPath: "value")
    r.record("isa_restored", object_getClass(m) == beforeClass)
}
