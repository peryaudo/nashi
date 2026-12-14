// SPDX-License-Identifier: Apache-2.0
// U17/I1: observationInfo before, during and after registration.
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

private final class Model: NSObject {
    @objc dynamic var value: Int = 1
    @objc dynamic var other: Int = 100
    @objc dynamic var name: String = "n"
    @objc dynamic var label: String? = nil
}

func probe_Foundation_KVO_u17_observation_info(_ r: Recorder) {
    let m = Model()
    let o = Obs()
    r.record("before_nil", m.observationInfo == nil)
    m.addObserver(o, forKeyPath: "value", options: [], context: nil)
    r.record("registered_nil", m.observationInfo == nil)
    m.addObserver(o, forKeyPath: "other", options: [], context: nil)
    m.removeObserver(o, forKeyPath: "value")
    r.record("one_left_nil", m.observationInfo == nil)
    m.removeObserver(o, forKeyPath: "other")
    r.record("after_nil", m.observationInfo == nil)
}
