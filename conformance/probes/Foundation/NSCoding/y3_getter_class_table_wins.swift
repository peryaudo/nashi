// SPDX-License-Identifier: Apache-2.0
// Y3 (class_table_wins): what the archive and the decode record when classForKeyedArchiver answers: table.
import Foundation
import ProbeKit

class NSC_y3_class_table_wins_Base: NSObject, NSCoding {
    var value = 5
    override init() { super.init() }
    required init?(coder: NSCoder) { super.init(); value = coder.decodeInteger(forKey: "f") }
    func encode(with coder: NSCoder) { coder.encode(value, forKey: "f") }
}

final class NSC_y3_class_table_wins_Node: NSC_y3_class_table_wins_Base {
    nonisolated(unsafe) static var archiver: NSKeyedArchiver?
    nonisolated(unsafe) static var calls = 0
    override var classForKeyedArchiver: AnyClass? {
        Self.calls += 1
        if Self.calls == 1, let a = Self.archiver, "none" == "write" { a.encode(11, forKey: "g") }
        switch "table" {
        case "superclass", "table": return NSC_y3_class_table_wins_Base.self
        case "nil": return nil
        case "silent", "field": return NSC_y3_class_table_wins_Node.self
        default: return NSC_y3_class_table_wins_Node.self
        }
    }
}

func probe_Foundation_NSCoding_y3_getter_class_table_wins(_ r: Recorder) {
    typealias N = NSC_y3_class_table_wins_Node
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    N.archiver = archiver
    archiver.setClassName("probe.y3.node_named", for: N.self)
    archiver.setClassName("probe.y3.base_named", for: NSC_y3_class_table_wins_Base.self)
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
            if let d = o as? [String: Any], let n = d["$classname"] as? String { names.append(n) }
        }
    }
    r.record("class_names", names)
    r.record("top_keys", topKeys)
    r.record("getter_calls", N.calls)
    guard let reader = try? NSKeyedUnarchiver(forReadingFrom: data) else { r.record("reader", false); return }
    reader.requiresSecureCoding = false
    reader.setClass(N.self, forClassName: "probe.y3.node_named")
    reader.setClass(NSC_y3_class_table_wins_Base.self, forClassName: "probe.y3.base_named")
    let root = reader.decodeObject(forKey: "root")
    r.record("root_is_node", root is N)
    r.record("root_is_base", root is NSC_y3_class_table_wins_Base)
    r.record("root_value", (root as? NSC_y3_class_table_wins_Base)?.value)
    r.record("top_g", reader.decodeInteger(forKey: "g"))
    r.record("error", reader.error == nil ? nil : (reader.error! as NSError).code)
}
