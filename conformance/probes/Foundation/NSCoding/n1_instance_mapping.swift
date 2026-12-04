// SPDX-License-Identifier: Apache-2.0
// N1: className(for:) of an archiver after its own setClassName(_:for:), and of the class, which
// the instance mapping does not set.
import Foundation
import ProbeKit

final class NSC_n1_instance_mapping_Node: NSObject, NSSecureCoding {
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

func probe_Foundation_NSCoding_n1_instance_mapping(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: true)
    archiver.setClassName("probe.N1.instance", for: NSC_n1_instance_mapping_Node.self)
    r.record("instance", archiver.className(for: NSC_n1_instance_mapping_Node.self))
    r.record("class", NSKeyedArchiver.className(for: NSC_n1_instance_mapping_Node.self))
    archiver.setClassName(nil, for: NSC_n1_instance_mapping_Node.self)
    r.record("instance_after_clear", archiver.className(for: NSC_n1_instance_mapping_Node.self))
}
