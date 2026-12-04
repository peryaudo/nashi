// SPDX-License-Identifier: Apache-2.0
// O3: a Node whose next is itself, round-tripped: the name, and whether result.next === result.
import Foundation
import ProbeKit

final class NSC_o3_self_cycle_Node: NSObject, NSSecureCoding {
    static var supportsSecureCoding: Bool { true }
    let name: String
    var next: NSC_o3_self_cycle_Node?
    init(name: String) {
        self.name = name
        super.init()
    }
    init?(coder: NSCoder) {
        guard let name = coder.decodeObject(of: NSString.self, forKey: "name") else { return nil }
        self.name = name as String
        super.init()
        next = coder.decodeObject(of: NSC_o3_self_cycle_Node.self, forKey: "next")
    }
    func encode(with coder: NSCoder) {
        coder.encode(NSString(string: name), forKey: "name")
        coder.encode(next, forKey: "next")
    }
}

func probe_Foundation_NSCoding_o3_self_cycle(_ r: Recorder) {
    let root = NSC_o3_self_cycle_Node(name: "self")
    root.next = root
    let data = (try? NSKeyedArchiver.archivedData(withRootObject: root, requiringSecureCoding: true)) ?? Data()
    var threw = false
    var result: NSC_o3_self_cycle_Node? = nil
    do {
        result = try NSKeyedUnarchiver.unarchivedObject(ofClass: NSC_o3_self_cycle_Node.self, from: data)
    } catch {
        threw = true
    }
    r.record("threw", threw)
    r.record("non_nil", result != nil)
    r.record("name", result?.name)
    r.record("next_is_self", result.map { $0.next === $0 })
}
