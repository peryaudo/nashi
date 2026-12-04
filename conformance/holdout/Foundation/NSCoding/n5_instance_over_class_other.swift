// SPDX-License-Identifier: Apache-2.0
// N5: as the public probe n5_instance_over_class, with the name "probe.N5o.Y" and the
// instance mapping to Node beside the class mapping to Node2: which class is built.
import Foundation
import ProbeKit

/// An unarchiver from init(forReadingFrom:), or nil if it threw.
private func reader(_ data: Data) -> NSKeyedUnarchiver? {
    try? NSKeyedUnarchiver(forReadingFrom: data)
}

final class NSC_n5_instance_over_class_other_Node: NSObject, NSSecureCoding {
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

final class NSC_n5_instance_over_class_other_Node2: NSObject, NSSecureCoding {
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

func probe_Foundation_NSCoding_n5_instance_over_class_other(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: true)
    archiver.setClassName("probe.N5o.Y", for: NSC_n5_instance_over_class_other_Node.self)
    archiver.encode(NSC_n5_instance_over_class_other_Node(name: "swapped"), forKey: "n")
    archiver.finishEncoding()
    let data = archiver.encodedData
    NSKeyedUnarchiver.setClass(NSC_n5_instance_over_class_other_Node2.self, forClassName: "probe.N5o.Y")
    guard let u = reader(data) else {
        NSKeyedUnarchiver.setClass(nil, forClassName: "probe.N5o.Y")
        r.record("opened", false)
        return
    }
    r.record("opened", true)

    u.setClass(NSC_n5_instance_over_class_other_Node.self, forClassName: "probe.N5o.Y")
    let object = u.decodeObject(of: [NSC_n5_instance_over_class_other_Node.self, NSC_n5_instance_over_class_other_Node2.self], forKey: "n")
    NSKeyedUnarchiver.setClass(nil, forClassName: "probe.N5o.Y")
    r.record("is_node2", object is NSC_n5_instance_over_class_other_Node2)
    r.record("is_node", object is NSC_n5_instance_over_class_other_Node)
}
