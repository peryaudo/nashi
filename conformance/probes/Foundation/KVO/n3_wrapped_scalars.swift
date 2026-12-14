// SPDX-License-Identifier: Apache-2.0
// N3: scalar and structure values are wrapped as KVC wraps them.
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

private final class Scalars: NSObject {
    @objc dynamic var flag: Bool = false
    @objc dynamic var ratio: Double = 1.5
    @objc dynamic var range = NSRange(location: 1, length: 2)
}

private final class Values: NSObject {
    var log: [String] = []
    override func observeValue(forKeyPath keyPath: String?, of object: Any?, change: [NSKeyValueChangeKey: Any]?, context: UnsafeMutableRawPointer?) {
        let new = change?[.newKey]
        switch keyPath {
        case "flag": log.append("flag \((new as? NSNumber)?.boolValue == true)")
        case "ratio": log.append("ratio \((new as? NSNumber)?.doubleValue ?? -1)")
        default:
            let v = (new as? NSValue)?.rangeValue
            log.append("range \(v?.location ?? -1) \(v?.length ?? -1)")
        }
    }
}

func probe_Foundation_KVO_n3_wrapped_scalars(_ r: Recorder) {
    let m = Scalars()
    let o = Values()
    for k in ["flag", "ratio", "range"] { m.addObserver(o, forKeyPath: k, options: [.new], context: nil) }
    m.flag = true
    m.ratio = 2.25
    m.range = NSRange(location: 3, length: 4)
    for k in ["flag", "ratio", "range"] { m.removeObserver(o, forKeyPath: k) }
    r.record("log", o.log)
}
