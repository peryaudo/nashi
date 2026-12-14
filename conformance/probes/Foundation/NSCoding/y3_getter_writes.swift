// SPDX-License-Identifier: Apache-2.0
// Y3: classForKeyedArchiver writes a field and a conditional reference to itself through the
// archiver that is encoding it; records where those land, the call order, and the decode.
import Foundation
import ProbeKit

final class NSC_y3_getter_writes_Node: NSObject, NSCoding {
    nonisolated(unsafe) static var log: [String] = []
    nonisolated(unsafe) static var archiver: NSKeyedArchiver?
    nonisolated(unsafe) static var getterCalls = 0
    nonisolated(unsafe) static var inits = 0
    nonisolated(unsafe) static var seen: [String: Any] = [:]
    var value = 5

    override init() { super.init() }
    required init?(coder: NSCoder) {
        super.init()
        Self.inits += 1
        value = coder.decodeInteger(forKey: "f")
        Self.seen["f"] = coder.decodeInteger(forKey: "f")
        Self.seen["has_f"] = coder.containsValue(forKey: "f")
        Self.seen["g"] = coder.decodeInteger(forKey: "g")
        Self.seen["has_g"] = coder.containsValue(forKey: "g")
        let c = coder.decodeObject(forKey: "c")
        Self.seen["c"] = c == nil ? "nil" : (c as AnyObject === self ? "self" : "other")
    }
    func encode(with coder: NSCoder) {
        Self.log.append("encode")
        coder.encode(value, forKey: "f")
    }
    override var classForKeyedArchiver: AnyClass? {
        Self.log.append("getter")
        Self.getterCalls += 1
        if Self.getterCalls == 1, let a = Self.archiver {
            a.encode(11, forKey: "g")
            a.encodeConditionalObject(self, forKey: "c")
        }
        return type(of: self)
    }
}

/// The probe host's module name, which differs between hosts, as "<module>".
private func moduleFree(_ name: String) -> String {
    let module = String(reflecting: NSC_y3_getter_writes_Node.self).prefix { $0 != "." }
    return name.hasPrefix(module + ".") ? "<module>" + name.dropFirst(module.count) : name
}

private func describe(_ v: Any) -> Any {
    if let s = v as? String { return moduleFree(s) }
    if let n = v as? NSNumber { return n.doubleValue }
    return "<ref>"
}

private func summary(_ data: Data) -> [String: Any] {
    guard let plist = try? PropertyListSerialization.propertyList(from: data, options: [], format: nil),
          let top = plist as? [String: Any] else { return ["readable": false] }
    let topScope = top["$top"] as? [String: Any] ?? [:]
    var topDesc: [String: Any] = [:]
    for (k, v) in topScope { topDesc[k] = describe(v) }
    var objects: [Any] = []
    var classes: [Any] = []
    for o in (top["$objects"] as? [Any]) ?? [] {
        if let d = o as? [String: Any] {
            var m: [String: Any] = [:]
            for (k, v) in d { m[k] = describe(v) }
            if let name = d["$classname"] as? String {
                classes.append(["classname": moduleFree(name),
                                "classes": (d["$classes"] as? [String])?.map(moduleFree) as Any])
            }
            objects.append(["keys": d.keys.sorted(), "values": m])
        } else {
            objects.append(describe(o))
        }
    }
    return ["readable": true, "top_keys": topScope.keys.sorted(), "top": topDesc,
            "objects": objects, "class_records": classes]
}

func probe_Foundation_NSCoding_y3_getter_writes(_ r: Recorder) {
    typealias N = NSC_y3_getter_writes_Node
    let node = N()
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    N.archiver = archiver
    archiver.encode(node, forKey: "root")
    r.record("log_before_finish", N.log)
    archiver.finishEncoding()
    r.record("log_after_finish", N.log)
    N.archiver = nil
    let data = archiver.encodedData
    r.record("archive", summary(data))

    guard let reader = try? NSKeyedUnarchiver(forReadingFrom: data) else {
        r.record("reader", false)
        return
    }
    reader.requiresSecureCoding = false
    let root = reader.decodeObject(forKey: "root")
    r.record("root_is_node", root is N)
    r.record("root_value", (root as? N)?.value)
    r.record("top_has_g", reader.containsValue(forKey: "g"))
    r.record("top_g", reader.decodeInteger(forKey: "g"))
    let c = reader.decodeObject(forKey: "c")
    r.record("top_c", c == nil ? "nil" : (c as AnyObject === root as AnyObject ? "root" : "other"))
    r.record("inits", N.inits)
    r.record("init_seen", N.seen)
    r.record("error", reader.error == nil ? nil : (reader.error! as NSError).code)
}
