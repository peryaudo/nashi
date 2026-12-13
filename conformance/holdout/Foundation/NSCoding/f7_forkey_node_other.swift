// SPDX-License-Identifier: Apache-2.0
// F7 (b): decodeTopLevelObject(forKey:) of a key holding a Node under secure coding.
// Holdout twin: other inputs.
import Foundation
import ProbeKit

/// An error as its domain and code only.
private func errorInfo(_ error: (any Error)?) -> [String: Any]? {
    guard let error = error else { return nil }
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

final class NSC_f7_forkey_node_other_Node: NSObject, NSSecureCoding {
    nonisolated(unsafe) static var initCalls = 0
    static var supportsSecureCoding: Bool { true }
    let v: Int
    init(v: Int) {
        self.v = v
        super.init()
    }
    init?(coder: NSCoder) {
        NSC_f7_forkey_node_other_Node.initCalls += 1
        self.v = coder.decodeInteger(forKey: "v")
        super.init()
    }
    func encode(with coder: NSCoder) {
        coder.encode(v, forKey: "v")
    }
}

func probe_Foundation_NSCoding_f7_forkey_node_other(_ r: Recorder) {
    NSC_f7_forkey_node_other_Node.initCalls = 0
    let archiver = NSKeyedArchiver(requiringSecureCoding: true)
    archiver.encode(NSC_f7_forkey_node_other_Node(v: -4), forKey: "m")
    archiver.finishEncoding()
    guard let u = try? NSKeyedUnarchiver(forReadingFrom: archiver.encodedData) else {
        r.record("opened", false)
        return
    }
    r.record("opened", true)
    var threw = false
    var caught: (any Error)? = nil
    var value: Any? = nil
    do {
        value = try u.decodeTopLevelObject(forKey: "m")
    } catch {
        threw = true
        caught = error
    }
    r.record("threw", threw)
    r.record("thrown", errorInfo(caught))
    r.record("value_is_nil", value == nil)
    r.record("node_value", (value as? NSC_f7_forkey_node_other_Node)?.v)
    r.record("node_init_calls", NSC_f7_forkey_node_other_Node.initCalls)
    r.record("error_after", errorInfo(u.error))
}
