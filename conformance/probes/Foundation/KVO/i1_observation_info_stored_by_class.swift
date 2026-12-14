// SPDX-License-Identifier: Apache-2.0
// I1: a class that stores observationInfo itself by overriding the property.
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

private final class Stored: NSObject {
    var box: UnsafeMutableRawPointer?
    var sets = 0
    @objc dynamic var value: Int = 1
    override var observationInfo: UnsafeMutableRawPointer? {
        get { box }
        set {
            box = newValue
            sets += 1
        }
    }
}

func probe_Foundation_KVO_i1_observation_info_stored_by_class(_ r: Recorder) {
    let m = Stored()
    let o = Obs()
    o.expected = m
    m.addObserver(o, forKeyPath: "value", options: [.new], context: nil)
    r.record("stored", m.box != nil)
    r.record("set_called", m.sets > 0)
    m.value = 2
    m.removeObserver(o, forKeyPath: "value")
    r.record("cleared", m.box == nil)
    r.record("log", o.log)
}
