// SPDX-License-Identifier: Apache-2.0
// O3: two Nodes pointing at each other, round-tripped: whether a.next!.next === a, and the names.
import Foundation
import ProbeKit

final class NSC_o3_two_cycle_Node: NSObject, NSSecureCoding {
    static var supportsSecureCoding: Bool { true }
    let name: String
    var next: NSC_o3_two_cycle_Node?
    init(name: String) {
        self.name = name
        super.init()
    }
    init?(coder: NSCoder) {
        guard let name = coder.decodeObject(of: NSString.self, forKey: "name") else { return nil }
        self.name = name as String
        super.init()
        next = coder.decodeObject(of: NSC_o3_two_cycle_Node.self, forKey: "next")
    }
    func encode(with coder: NSCoder) {
        coder.encode(NSString(string: name), forKey: "name")
        coder.encode(next, forKey: "next")
    }
}

func probe_Foundation_NSCoding_o3_two_cycle(_ r: Recorder) {
    let root = NSC_o3_two_cycle_Node(name: "a")
    let b = NSC_o3_two_cycle_Node(name: "b")
    root.next = b
    b.next = root
    let data = (try? NSKeyedArchiver.archivedData(withRootObject: root, requiringSecureCoding: true)) ?? Data()
    var threw = false
    var result: NSC_o3_two_cycle_Node? = nil
    do {
        result = try NSKeyedUnarchiver.unarchivedObject(ofClass: NSC_o3_two_cycle_Node.self, from: data)
    } catch {
        threw = true
    }
    r.record("threw", threw)
    r.record("non_nil", result != nil)
    r.record("name", result?.name)
    r.record("next_name", result?.next?.name)
    r.record("back_to_root", result.map { $0.next?.next === $0 })
}
