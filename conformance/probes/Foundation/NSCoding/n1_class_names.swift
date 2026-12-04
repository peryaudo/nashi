// SPDX-License-Identifier: Apache-2.0
// N1: className(for:) of the class and of an instance, before and after the class method
// setClassName("probe.N1.Node", for:), and after setting it back to nil.
import Foundation
import ProbeKit

final class NSC_n1_class_names_Node: NSObject, NSSecureCoding {
    static var supportsSecureCoding: Bool { true }
    let name: String
    init(name: String) {
        self.name = name
        super.init()
    }
    init?(coder: NSCoder) {
        guard let name = coder.decodeObject(of: NSString.self, forKey: "name") else { return nil }
        self.name = name as String
        super.init()
    }
    func encode(with coder: NSCoder) {
        coder.encode(NSString(string: name), forKey: "name")
    }
}

func probe_Foundation_NSCoding_n1_class_names(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: true)
    r.record("class_before", NSKeyedArchiver.className(for: NSC_n1_class_names_Node.self))
    r.record("instance_before", archiver.className(for: NSC_n1_class_names_Node.self))
    NSKeyedArchiver.setClassName("probe.N1.Node", for: NSC_n1_class_names_Node.self)
    r.record("class_after_set", NSKeyedArchiver.className(for: NSC_n1_class_names_Node.self))
    r.record("instance_after_set", archiver.className(for: NSC_n1_class_names_Node.self))
    r.record("new_instance_after_set", NSKeyedArchiver(requiringSecureCoding: true).className(for: NSC_n1_class_names_Node.self))
    NSKeyedArchiver.setClassName(nil, for: NSC_n1_class_names_Node.self)
    r.record("class_after_clear", NSKeyedArchiver.className(for: NSC_n1_class_names_Node.self))
}
