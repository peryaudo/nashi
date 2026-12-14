// SPDX-License-Identifier: Apache-2.0
// Y3: class-name table has an entry only for the original class; the getter answers the superclass.
import Foundation
import ProbeKit

class NSC_y3_table_orig_Base: NSObject, NSCoding {
    var value = 5
    override init() { super.init() }
    required init?(coder: NSCoder) { super.init(); value = coder.decodeInteger(forKey: "f") }
    func encode(with coder: NSCoder) { coder.encode(value, forKey: "f") }
}

final class NSC_y3_table_orig_Node: NSC_y3_table_orig_Base {
    nonisolated(unsafe) static var calls = 0
    override var classForKeyedArchiver: AnyClass? {
        Self.calls += 1
        return NSC_y3_table_orig_Base.self
    }
}

/// The probe host's module name, which differs between hosts, as "<module>".
private func moduleFree(_ name: String) -> String {
    let module = String(reflecting: NSC_y3_table_orig_Node.self).prefix { $0 != "." }
    return name.hasPrefix(module + ".") ? "<module>" + name.dropFirst(module.count) : name
}

func probe_Foundation_NSCoding_y3_getter_table_original_only(_ r: Recorder) {
    typealias N = NSC_y3_table_orig_Node
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    archiver.setClassName("probe.y3.orig_named", for: N.self)
    archiver.encode(N(), forKey: "root")
    archiver.finishEncoding()
    let data = archiver.encodedData
    var names: [String] = []
    if let plist = try? PropertyListSerialization.propertyList(from: data, options: [], format: nil),
       let top = plist as? [String: Any] {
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
    r.record("getter_calls", N.calls)
    guard let reader = try? NSKeyedUnarchiver(forReadingFrom: data) else { r.record("reader", false); return }
    reader.requiresSecureCoding = false
    reader.setClass(N.self, forClassName: "probe.y3.orig_named")
    let root = reader.decodeObject(forKey: "root")
    r.record("root_is_node", root is N)
    r.record("root_is_base", root is NSC_y3_table_orig_Base)
    r.record("root_value", (root as? NSC_y3_table_orig_Base)?.value)
    r.record("error", reader.error == nil ? nil : (reader.error! as NSError).code)
}
