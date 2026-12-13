// SPDX-License-Identifier: Apache-2.0
// F7 (b): decodeTopLevelObject(forKey:) of a key holding a Node under secure coding.
import Foundation
import ProbeKit

/// An error as its domain and code only.
private func errorInfo(_ error: (any Error)?) -> [String: Any]? {
    guard let error = error else { return nil }
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

final class NSCr2_f7_forkey_node_Node: NSObject, NSSecureCoding {
    nonisolated(unsafe) static var initCalls = 0
    static var supportsSecureCoding: Bool { true }
    let v: Int
    init(v: Int) {
        self.v = v
        super.init()
    }
    init?(coder: NSCoder) {
        NSCr2_f7_forkey_node_Node.initCalls += 1
        self.v = coder.decodeInteger(forKey: "v")
        super.init()
    }
    func encode(with coder: NSCoder) {
        coder.encode(v, forKey: "v")
    }
}

func probe_Foundation_NSCoding_f7_forkey_node(_ r: Recorder) {
    NSCr2_f7_forkey_node_Node.initCalls = 0
    let archiver = NSKeyedArchiver(requiringSecureCoding: true)
    archiver.encode(NSCr2_f7_forkey_node_Node(v: 17), forKey: "n")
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
        value = try u.decodeTopLevelObject(forKey: "n")
    } catch {
        threw = true
        caught = error
    }
    r.record("threw", threw)
    r.record("thrown", errorInfo(caught))
    r.record("value_is_nil", value == nil)
    r.record("node_value", (value as? NSCr2_f7_forkey_node_Node)?.v)
    r.record("node_init_calls", NSCr2_f7_forkey_node_Node.initCalls)
    r.record("error_after", errorInfo(u.error))
}
