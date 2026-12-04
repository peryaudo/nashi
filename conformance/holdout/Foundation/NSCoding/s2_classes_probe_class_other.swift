// SPDX-License-Identifier: Apache-2.0
// S2: as the public probe s2_classes_probe_class, with [NSData.self, NSDate.self] asked for
// under the key "w": the value, whether Node's init(coder:) ran, and the top-level result.
import Foundation
import ProbeKit

/// An error as its domain and code only.
private func errorInfo(_ error: (any Error)?) -> [String: Any]? {
    guard let error = error else { return nil }
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

private func errorText(_ error: (any Error)?) -> [String: Any] {
    guard let error = error else { return ["none": true] }
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

final class NSC_s2_classes_probe_class_other_Node: NSObject, NSSecureCoding {
    nonisolated(unsafe) static var initCalls = 0
    static var supportsSecureCoding: Bool { true }
    override init() {
        super.init()
    }
    init?(coder: NSCoder) {
        NSC_s2_classes_probe_class_other_Node.initCalls += 1
        super.init()
    }
    func encode(with coder: NSCoder) {
        coder.encode(Int(4), forKey: "j")
    }
}

final class NSC_s2_classes_probe_class_other_Holder: NSObject, NSSecureCoding {
    nonisolated(unsafe) static var log: [String: Any] = [:]
    static var supportsSecureCoding: Bool { true }
    override init() {
        super.init()
    }
    init?(coder: NSCoder) {
        super.init()
        let value = coder.decodeObject(of: [NSData.self, NSDate.self], forKey: "w")
        NSC_s2_classes_probe_class_other_Holder.log["value_is_nil"] = value == nil
        NSC_s2_classes_probe_class_other_Holder.log["error"] = errorText(coder.error)
    }
    func encode(with coder: NSCoder) {
        coder.encode(NSC_s2_classes_probe_class_other_Node(), forKey: "w")
    }
}

func probe_Foundation_NSCoding_s2_classes_probe_class_other(_ r: Recorder) {
    NSC_s2_classes_probe_class_other_Holder.log = [:]
    NSC_s2_classes_probe_class_other_Node.initCalls = 0
    let root = NSC_s2_classes_probe_class_other_Holder()
    var archived = true
    var data = Data()
    do {
        data = try NSKeyedArchiver.archivedData(withRootObject: root, requiringSecureCoding: true)
    } catch {
        archived = false
    }
    r.record("archived", archived)
    var threw = false
    var caught: (any Error)? = nil
    var result: NSC_s2_classes_probe_class_other_Holder? = nil
    do {
        result = try NSKeyedUnarchiver.unarchivedObject(ofClass: NSC_s2_classes_probe_class_other_Holder.self, from: data)
    } catch {
        threw = true
        caught = error
    }
    r.record("inside_init", NSC_s2_classes_probe_class_other_Holder.log)
    r.record("node_init_calls", NSC_s2_classes_probe_class_other_Node.initCalls)
    r.record("threw", threw)
    r.record("error", errorInfo(caught))
    r.record("result_is_nil", result == nil)
    NSC_s2_classes_probe_class_other_Holder.log = [:]
}
