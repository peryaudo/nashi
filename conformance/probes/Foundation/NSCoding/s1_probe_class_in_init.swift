// SPDX-License-Identifier: Apache-2.0
// S1: decodeObject(of: NSString.self, forKey:) inside init(coder:) of a key holding a Node (a
// probe class that is not a property-list type): the value, whether Node's init(coder:) ran, and
// what the top-level unarchivedObject(ofClass:from:) does.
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

final class NSC_s1_probe_class_in_init_Node: NSObject, NSSecureCoding {
    nonisolated(unsafe) static var initCalls = 0
    static var supportsSecureCoding: Bool { true }
    override init() {
        super.init()
    }
    init?(coder: NSCoder) {
        NSC_s1_probe_class_in_init_Node.initCalls += 1
        super.init()
    }
    func encode(with coder: NSCoder) {
        coder.encode(Int(1), forKey: "k")
    }
}

final class NSC_s1_probe_class_in_init_Holder: NSObject, NSSecureCoding {
    nonisolated(unsafe) static var log: [String: Any] = [:]
    static var supportsSecureCoding: Bool { true }
    override init() {
        super.init()
    }
    init?(coder: NSCoder) {
        super.init()
        let value = coder.decodeObject(of: NSString.self, forKey: "v")
        NSC_s1_probe_class_in_init_Holder.log["value_is_nil"] = value == nil
        NSC_s1_probe_class_in_init_Holder.log["error"] = errorText(coder.error)
    }
    func encode(with coder: NSCoder) {
        coder.encode(NSC_s1_probe_class_in_init_Node(), forKey: "v")
    }
}

func probe_Foundation_NSCoding_s1_probe_class_in_init(_ r: Recorder) {
    NSC_s1_probe_class_in_init_Holder.log = [:]
    NSC_s1_probe_class_in_init_Node.initCalls = 0
    let root = NSC_s1_probe_class_in_init_Holder()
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
    var result: NSC_s1_probe_class_in_init_Holder? = nil
    do {
        result = try NSKeyedUnarchiver.unarchivedObject(ofClass: NSC_s1_probe_class_in_init_Holder.self, from: data)
    } catch {
        threw = true
        caught = error
    }
    r.record("inside_init", NSC_s1_probe_class_in_init_Holder.log)
    r.record("node_init_calls", NSC_s1_probe_class_in_init_Node.initCalls)
    r.record("threw", threw)
    r.record("error", errorInfo(caught))
    r.record("result_is_nil", result == nil)
    NSC_s1_probe_class_in_init_Holder.log = [:]
}
