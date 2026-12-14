// SPDX-License-Identifier: Apache-2.0
// A key path of three keys with a replaced middle object.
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

private final class Leaf: NSObject {
    @objc dynamic var text: String
    init(_ text: String) { self.text = text }
}

private final class Mid: NSObject {
    @objc dynamic var leaf: Leaf
    init(_ text: String) { leaf = Leaf(text) }
}

private final class Top: NSObject {
    @objc dynamic var mid = Mid("s")
}

func probe_Foundation_KVO_u15_deep_path_other(_ r: Recorder) {
    let m = Top()
    let o = Obs()
    o.expected = m
    m.addObserver(o, forKeyPath: "mid.leaf.text", options: [.old, .new], context: nil)
    m.mid.leaf.text = "t"
    m.mid = Mid("u")
    m.mid.leaf = Leaf("v")
    m.removeObserver(o, forKeyPath: "mid.leaf.text")
    r.record("log", o.log)
}
