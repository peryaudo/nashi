// SPDX-License-Identifier: Apache-2.0
// N4: the archive of N3 read by an unarchiver with its own setClass(_:forClassName:): the node,
// its name, and class(forClassName:) of the instance and of the class.
import Foundation
import ProbeKit

/// An unarchiver from init(forReadingFrom:), or nil if it threw.
private func reader(_ data: Data) -> NSKeyedUnarchiver? {
    try? NSKeyedUnarchiver(forReadingFrom: data)
}

final class NSC_n4_instance_class_map_Node: NSObject, NSSecureCoding {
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

func probe_Foundation_NSCoding_n4_instance_class_map(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: true)
    archiver.setClassName("probe.N4.X", for: NSC_n4_instance_class_map_Node.self)
    archiver.encode(NSC_n4_instance_class_map_Node(name: "mapped"), forKey: "n")
    archiver.finishEncoding()
    let data = archiver.encodedData
    guard let u = reader(data) else {
        r.record("opened", false)
        return
    }
    r.record("opened", true)

    u.setClass(NSC_n4_instance_class_map_Node.self, forClassName: "probe.N4.X")
    let node = u.decodeObject(of: NSC_n4_instance_class_map_Node.self, forKey: "n")
    r.record("name", node?.name)
    r.record("instance_map_is_node", u.`class`(forClassName: "probe.N4.X").map { ObjectIdentifier($0) == ObjectIdentifier(NSC_n4_instance_class_map_Node.self) })
    r.record("class_map_is_nil", NSKeyedUnarchiver.`class`(forClassName: "probe.N4.X") == nil)
}
