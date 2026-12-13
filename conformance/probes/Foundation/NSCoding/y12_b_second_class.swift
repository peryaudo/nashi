// SPDX-License-Identifier: Apache-2.0
// Y12 (b): a key read with decodeObject(of: Node.self) and then with decodeObject(of: NSString.self).
import Foundation
import ProbeKit

/// An error as its domain and code only.
private func errorInfo(_ error: (any Error)?) -> [String: Any]? {
    guard let error = error else { return nil }
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}
final class NSC_y12_b_second_class_Node: NSObject, NSSecureCoding {
    nonisolated(unsafe) static var inits = 0
    static var supportsSecureCoding: Bool { true }
    override init() {
        super.init()
    }
    init?(coder: NSCoder) {
        NSC_y12_b_second_class_Node.inits += 1
        super.init()
    }
    func encode(with coder: NSCoder) {
        coder.encode(NSString(string: "v"), forKey: "v")
    }
}

func probe_Foundation_NSCoding_y12_b_second_class(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: true)
    archiver.encode(NSC_y12_b_second_class_Node(), forKey: "n")
    archiver.finishEncoding()
    NSC_y12_b_second_class_Node.inits = 0
    guard let u = try? NSKeyedUnarchiver(forReadingFrom: archiver.encodedData) else {
        r.record("opened", false)
        return
    }
    let first = u.decodeObject(of: NSC_y12_b_second_class_Node.self, forKey: "n")
    r.record("first_is_nil", first == nil)
    r.record("error_after_first", errorInfo(u.error))
    let second = u.decodeObject(of: NSString.self, forKey: "n")
    r.record("second_is_nil", second == nil)
    r.record("second_is_node", (second as Any?) is NSC_y12_b_second_class_Node)
    r.record("second_same_instance", (second as AnyObject?) === (first as AnyObject?))
    r.record("error_after_second", errorInfo(u.error))
    r.record("inits", NSC_y12_b_second_class_Node.inits)
}
