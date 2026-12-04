// SPDX-License-Identifier: Apache-2.0
// N7: setClass(Node.self, forClassName: "NSMutableString") on an unarchiver (instance), Node being
// a probe class, reading a root NSMutableString, which is archived with a $classname, with
// decodeObject(of: [NSString.self, Node.self], forKey: "root"): which class was built, and error.
import Foundation
import ProbeKit

/// An error as its domain and code only.
private func errorInfo(_ error: (any Error)?) -> [String: Any]? {
    guard let error = error else { return nil }
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

final class NSC_n7_mutable_string_to_probe_class_Node: NSObject, NSSecureCoding {
    nonisolated(unsafe) static var initCalls = 0
    static var supportsSecureCoding: Bool { true }
    override init() {
        super.init()
    }
    init?(coder: NSCoder) {
        NSC_n7_mutable_string_to_probe_class_Node.initCalls += 1
        super.init()
    }
    func encode(with coder: NSCoder) {
    }
}

func probe_Foundation_NSCoding_n7_mutable_string_to_probe_class(_ r: Recorder) {
    NSC_n7_mutable_string_to_probe_class_Node.initCalls = 0
    let root = NSMutableString(string: "abc")
    let data = (try? NSKeyedArchiver.archivedData(withRootObject: root, requiringSecureCoding: true)) ?? Data()
    guard let u = try? NSKeyedUnarchiver(forReadingFrom: data) else {
        r.record("opened", false)
        return
    }
    r.record("opened", true)
    u.setClass(NSC_n7_mutable_string_to_probe_class_Node.self, forClassName: "NSMutableString")
    let object = u.decodeObject(of: [NSString.self, NSC_n7_mutable_string_to_probe_class_Node.self], forKey: "root")
    r.record("is_nil", object == nil)
    r.record("is_string", object is NSString)
    r.record("string", (object as? NSString).map { $0 as String })
    r.record("is_node", object is NSC_n7_mutable_string_to_probe_class_Node)
    r.record("node_init_calls", NSC_n7_mutable_string_to_probe_class_Node.initCalls)
    r.record("error", errorInfo(u.error))
}
