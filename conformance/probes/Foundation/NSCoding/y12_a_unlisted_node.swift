// SPDX-License-Identifier: Apache-2.0
// Y12 (a): decodeObject(forKey:) with no class list of a key holding a Node, on a secure reader.
import Foundation
import ProbeKit

/// An error as its domain and code only.
private func errorInfo(_ error: (any Error)?) -> [String: Any]? {
    guard let error = error else { return nil }
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}
final class NSC_y12_a_unlisted_node_Node: NSObject, NSSecureCoding {
    nonisolated(unsafe) static var inits = 0
    static var supportsSecureCoding: Bool { true }
    override init() {
        super.init()
    }
    init?(coder: NSCoder) {
        NSC_y12_a_unlisted_node_Node.inits += 1
        super.init()
    }
    func encode(with coder: NSCoder) {
        coder.encode(NSString(string: "v"), forKey: "v")
    }
}

func probe_Foundation_NSCoding_y12_a_unlisted_node(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: true)
    archiver.encode(NSC_y12_a_unlisted_node_Node(), forKey: "n")
    archiver.finishEncoding()
    NSC_y12_a_unlisted_node_Node.inits = 0
    guard let u = try? NSKeyedUnarchiver(forReadingFrom: archiver.encodedData) else {
        r.record("opened", false)
        return
    }
    r.record("secure", u.requiresSecureCoding)
    let v = u.decodeObject(forKey: "n")
    r.record("result_is_nil", v == nil)
    r.record("result_is_node", v is NSC_y12_a_unlisted_node_Node)
    r.record("error", errorInfo(u.error))
    r.record("inits", NSC_y12_a_unlisted_node_Node.inits)
}
