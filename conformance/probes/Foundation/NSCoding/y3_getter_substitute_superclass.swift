// SPDX-License-Identifier: Apache-2.0
// Y3 (substitute_superclass): what the archive and the decode record when classForKeyedArchiver answers: superclass.
import Foundation
import ProbeKit

class NSC_y3_substitute_superclass_Base: NSObject, NSCoding {
    var value = 5
    override init() { super.init() }
    required init?(coder: NSCoder) { super.init(); value = coder.decodeInteger(forKey: "f") }
    func encode(with coder: NSCoder) { coder.encode(value, forKey: "f") }
}

final class NSC_y3_substitute_superclass_Node: NSC_y3_substitute_superclass_Base {
    nonisolated(unsafe) static var archiver: NSKeyedArchiver?
    nonisolated(unsafe) static var calls = 0
    override var classForKeyedArchiver: AnyClass? {
        Self.calls += 1
        if Self.calls == 1, let a = Self.archiver, "none" == "write" { a.encode(11, forKey: "g") }
        switch "superclass" {
        case "superclass", "table": return NSC_y3_substitute_superclass_Base.self
        case "nil": return nil
        case "silent", "field": return NSC_y3_substitute_superclass_Node.self
        default: return NSC_y3_substitute_superclass_Node.self
        }
    }
}

/// The probe host's module name, which differs between hosts, as "<module>".
private func moduleFree(_ name: String) -> String {
    let module = String(reflecting: NSC_y3_substitute_superclass_Node.self).prefix { $0 != "." }
    return name.hasPrefix(module + ".") ? "<module>" + name.dropFirst(module.count) : name
}

func probe_Foundation_NSCoding_y3_getter_substitute_superclass(_ r: Recorder) {
    typealias N = NSC_y3_substitute_superclass_Node
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    N.archiver = archiver
    if "superclass" == "table" { archiver.setClassName("probe.y3.named", for: N.self) }
    archiver.encode(N(), forKey: "root")
    archiver.finishEncoding()
    N.archiver = nil
    let data = archiver.encodedData
    var names: [String] = []
    var topKeys: [String] = []
    if let plist = try? PropertyListSerialization.propertyList(from: data, options: [], format: nil),
       let top = plist as? [String: Any] {
        topKeys = (top["$top"] as? [String: Any] ?? [:]).keys.sorted()
        for o in (top["$objects"] as? [Any]) ?? [] {
            if let d = o as? [String: Any], let n = d["$classname"] as? String { names.append(moduleFree(n)) }
        }
    }
    // Use the oracle module spelling for class names from this probe's module.
    let modulePrefix = String(reflecting: N.self).prefix { $0 != "." } + "."
    r.record("class_names", names.map { name in
        guard name.hasPrefix(modulePrefix) else { return name }
        return "OracleHost." + name.dropFirst(modulePrefix.count)
    })
    r.record("top_keys", topKeys)
    r.record("getter_calls", N.calls)
    guard let reader = try? NSKeyedUnarchiver(forReadingFrom: data) else { r.record("reader", false); return }
    reader.requiresSecureCoding = false
    if "superclass" == "table" { reader.setClass(N.self, forClassName: "probe.y3.named") }
    let root = reader.decodeObject(forKey: "root")
    r.record("root_is_node", root is N)
    r.record("root_is_base", root is NSC_y3_substitute_superclass_Base)
    r.record("root_value", (root as? NSC_y3_substitute_superclass_Base)?.value)
    r.record("top_g", reader.decodeInteger(forKey: "g"))
    r.record("error", reader.error == nil ? nil : (reader.error! as NSError).code)
}
