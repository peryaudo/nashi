// SPDX-License-Identifier: Apache-2.0
// F7: decodeTopLevelObject(of: NSString.self, forKey:) of a key holding a Node (a probe class that
// is not a property-list type): whether it threw (domain and code), whether Node's init(coder:)
// ran, and error of the unarchiver afterwards.
import Foundation
import ProbeKit

/// An error as its domain and code only.
private func errorInfo(_ error: (any Error)?) -> [String: Any]? {
    guard let error = error else { return nil }
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

final class NSC_f7_top_level_probe_class_Node: NSObject, NSSecureCoding {
    nonisolated(unsafe) static var initCalls = 0
    static var supportsSecureCoding: Bool { true }
    override init() {
        super.init()
    }
    init?(coder: NSCoder) {
        NSC_f7_top_level_probe_class_Node.initCalls += 1
        super.init()
    }
    func encode(with coder: NSCoder) {
        coder.encode(Int(1), forKey: "k")
    }
}

func probe_Foundation_NSCoding_f7_top_level_probe_class(_ r: Recorder) {
    NSC_f7_top_level_probe_class_Node.initCalls = 0
    let node = NSC_f7_top_level_probe_class_Node()
    let archiver = NSKeyedArchiver(requiringSecureCoding: true)
    archiver.encode(node, forKey: "n")
    archiver.finishEncoding()
    guard let u = try? NSKeyedUnarchiver(forReadingFrom: archiver.encodedData) else {
        r.record("opened", false)
        return
    }
    r.record("opened", true)
    var threw = false
    var caught: (any Error)? = nil
    var value: NSString? = nil
    do {
        value = try u.decodeTopLevelObject(of: NSString.self, forKey: "n")
    } catch {
        threw = true
        caught = error
    }
    r.record("threw", threw)
    r.record("thrown", errorInfo(caught))
    r.record("value_is_nil", value == nil)
    r.record("node_init_calls", NSC_f7_top_level_probe_class_Node.initCalls)
    r.record("error_after", errorInfo(u.error))
}
