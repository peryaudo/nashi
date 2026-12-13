// SPDX-License-Identifier: Apache-2.0
// Y12 (c): a Node stored under two keys, read under "a", then with setClass mapping its archived name to Node2.
import Foundation
import ProbeKit

/// An error as its domain and code only.
private func errorInfo(_ error: (any Error)?) -> [String: Any]? {
    guard let error = error else { return nil }
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}
final class NSC_y12_c_remapped_class_Node: NSObject, NSSecureCoding {
    nonisolated(unsafe) static var inits = 0
    static var supportsSecureCoding: Bool { true }
    override init() {
        super.init()
    }
    init?(coder: NSCoder) {
        NSC_y12_c_remapped_class_Node.inits += 1
        super.init()
    }
    func encode(with coder: NSCoder) {
        coder.encode(NSString(string: "v"), forKey: "v")
    }
}

final class NSC_y12_c_remapped_class_Node2: NSObject, NSSecureCoding {
    nonisolated(unsafe) static var inits = 0
    static var supportsSecureCoding: Bool { true }
    override init() {
        super.init()
    }
    init?(coder: NSCoder) {
        NSC_y12_c_remapped_class_Node2.inits += 1
        super.init()
    }
    func encode(with coder: NSCoder) {
        coder.encode(NSString(string: "v"), forKey: "v")
    }
}

func probe_Foundation_NSCoding_y12_c_remapped_class(_ r: Recorder) {
    let node = NSC_y12_c_remapped_class_Node()
    let archiver = NSKeyedArchiver(requiringSecureCoding: true)
    archiver.setClassName("probe.y12.c.Node", for: NSC_y12_c_remapped_class_Node.self)
    archiver.encode(node, forKey: "a")
    archiver.encode(node, forKey: "b")
    archiver.finishEncoding()
    NSC_y12_c_remapped_class_Node.inits = 0
    NSC_y12_c_remapped_class_Node2.inits = 0
    guard let u = try? NSKeyedUnarchiver(forReadingFrom: archiver.encodedData) else {
        r.record("opened", false)
        return
    }
    u.setClass(NSC_y12_c_remapped_class_Node.self, forClassName: "probe.y12.c.Node")
    let first = u.decodeObject(of: NSC_y12_c_remapped_class_Node.self, forKey: "a")
    r.record("first_is_node", first != nil)
    u.setClass(NSC_y12_c_remapped_class_Node2.self, forClassName: "probe.y12.c.Node")
    let viaNode2 = u.decodeObject(of: NSC_y12_c_remapped_class_Node2.self, forKey: "b")
    r.record("node2_read_is_nil", viaNode2 == nil)
    r.record("node2_read_is_first", (viaNode2 as AnyObject?) === (first as AnyObject?))
    r.record("error_after_node2", errorInfo(u.error))
    let viaNode = u.decodeObject(of: NSC_y12_c_remapped_class_Node.self, forKey: "b")
    r.record("node_read_is_nil", viaNode == nil)
    r.record("node_read_is_first", (viaNode as AnyObject?) === (first as AnyObject?))
    r.record("error_after_node", errorInfo(u.error))
    r.record("node_inits", NSC_y12_c_remapped_class_Node.inits)
    r.record("node2_inits", NSC_y12_c_remapped_class_Node2.inits)
}
