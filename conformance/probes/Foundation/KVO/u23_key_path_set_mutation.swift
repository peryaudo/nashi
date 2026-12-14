// SPDX-License-Identifier: Apache-2.0
// S8/A6: the set-mutation key-path pair names the key of the path.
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

private final class Tagged: NSObject {
    var store: Set<NSSet> = [NSSet(object: "a"), NSSet(object: "b")]
    @objc var tags: NSSet { NSSet(array: Array(store)) }
}

func probe_Foundation_KVO_u23_key_path_set_mutation(_ r: Recorder) {
    let m = Tagged()
    let o = Obs()
    o.expected = m
    m.addObserver(o, forKeyPath: "tags", options: [.old, .new], context: nil)
    let objects: Set<NSSet> = [NSSet(object: "x")]
    m.willChangeValue(for: \.tags, withSetMutation: .union, using: objects)
    m.store.formUnion(objects)
    m.didChangeValue(for: \.tags, withSetMutation: .union, using: objects)
    m.removeObserver(o, forKeyPath: "tags")
    r.record("log", o.log)
}
