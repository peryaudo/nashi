// SPDX-License-Identifier: Apache-2.0
// R3: as the public probe r3_probe_class_as_other, with the roles swapped: a root Node2 read
// with unarchivedObject(ofClass: Node.self, from:): threw (domain and code) or nil, and which
// init(coder:) ran.
import Foundation
import ProbeKit

/// An error as its domain and code only.
private func errorInfo(_ error: (any Error)?) -> [String: Any]? {
    guard let error = error else { return nil }
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

final class NSC_r3_probe_class_mismatch_other_Node: NSObject, NSSecureCoding {
    nonisolated(unsafe) static var initCalls = 0
    static var supportsSecureCoding: Bool { true }
    override init() {
        super.init()
    }
    init?(coder: NSCoder) {
        NSC_r3_probe_class_mismatch_other_Node.initCalls += 1
        super.init()
    }
    func encode(with coder: NSCoder) {
        coder.encode(Int(7), forKey: "a")
    }
}

final class NSC_r3_probe_class_mismatch_other_Node2: NSObject, NSSecureCoding {
    nonisolated(unsafe) static var initCalls = 0
    static var supportsSecureCoding: Bool { true }
    override init() {
        super.init()
    }
    init?(coder: NSCoder) {
        NSC_r3_probe_class_mismatch_other_Node2.initCalls += 1
        super.init()
    }
    func encode(with coder: NSCoder) {
        coder.encode(Int(8), forKey: "b")
    }
}

func probe_Foundation_NSCoding_r3_probe_class_mismatch_other(_ r: Recorder) {
    NSC_r3_probe_class_mismatch_other_Node.initCalls = 0
    NSC_r3_probe_class_mismatch_other_Node2.initCalls = 0
    let root = NSC_r3_probe_class_mismatch_other_Node2()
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
    var result: NSC_r3_probe_class_mismatch_other_Node? = nil
    do {
        result = try NSKeyedUnarchiver.unarchivedObject(ofClass: NSC_r3_probe_class_mismatch_other_Node.self, from: data)
    } catch {
        threw = true
        caught = error
    }
    r.record("threw", threw)
    r.record("error", errorInfo(caught))
    r.record("result_is_nil", result == nil)
    r.record("node_init_calls", NSC_r3_probe_class_mismatch_other_Node.initCalls)
    r.record("node2_init_calls", NSC_r3_probe_class_mismatch_other_Node2.initCalls)
}
