// SPDX-License-Identifier: Apache-2.0
// U11: the four notifications of nested pairs with .prior.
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

private final class Manual: NSObject {
    var a = 1
    var b = 2
    @objc var first: Int { a }
    @objc var second: Int { b }
    @objc dynamic var auto = 3
}

func probe_Foundation_KVO_u11_nested_prior(_ r: Recorder) {
    let m = Manual()
    let o = Obs()
    o.expected = m
    m.addObserver(o, forKeyPath: "first", options: [.prior, .new], context: nil)
    m.addObserver(o, forKeyPath: "second", options: [.prior, .new], context: nil)
    m.willChangeValue(forKey: "first")
    o.log.append("mid")
    m.willChangeValue(forKey: "second")
    m.a = 10
    m.b = 20
    m.didChangeValue(forKey: "second")
    m.didChangeValue(forKey: "first")
    m.removeObserver(o, forKeyPath: "first")
    m.removeObserver(o, forKeyPath: "second")
    r.record("log", o.log)
}
