// SPDX-License-Identifier: Apache-2.0
// O3: as the public probe o3_self_cycle, with a three-node ring a, b, c.
import Foundation
import ProbeKit

final class NSC_o3_self_cycle_other_Node: NSObject, NSSecureCoding {
    static var supportsSecureCoding: Bool { true }
    let name: String
    var next: NSC_o3_self_cycle_other_Node?
    init(name: String) {
        self.name = name
        super.init()
    }
    init?(coder: NSCoder) {
        guard let name = coder.decodeObject(of: NSString.self, forKey: "name") else { return nil }
        self.name = name as String
        super.init()
        next = coder.decodeObject(of: NSC_o3_self_cycle_other_Node.self, forKey: "next")
    }
    func encode(with coder: NSCoder) {
        coder.encode(NSString(string: name), forKey: "name")
        coder.encode(next, forKey: "next")
    }
}

func probe_Foundation_NSCoding_o3_self_cycle_other(_ r: Recorder) {
    let root = NSC_o3_self_cycle_other_Node(name: "ring-a")
    let b = NSC_o3_self_cycle_other_Node(name: "ring-b")
    let c = NSC_o3_self_cycle_other_Node(name: "ring-c")
    root.next = b
    b.next = c
    c.next = root
    let data = (try? NSKeyedArchiver.archivedData(withRootObject: root, requiringSecureCoding: true)) ?? Data()
    var threw = false
    var result: NSC_o3_self_cycle_other_Node? = nil
    do {
        result = try NSKeyedUnarchiver.unarchivedObject(ofClass: NSC_o3_self_cycle_other_Node.self, from: data)
    } catch {
        threw = true
    }
    r.record("threw", threw)
    r.record("non_nil", result != nil)
    r.record("name", result?.name)
    r.record("names", [result?.next?.name, result?.next?.next?.name])
    r.record("back_to_root", result.map { $0.next?.next?.next === $0 })
}
