// SPDX-License-Identifier: Apache-2.0
// N5: an archive written under "probe.N5.X" read with the class method setClass(_:forClassName:)
// and unarchivedObject(ofClass:from:): the node.
import Foundation
import ProbeKit

final class NSC_n5_class_map_Node: NSObject, NSSecureCoding {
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

func probe_Foundation_NSCoding_n5_class_map(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: true)
    archiver.setClassName("probe.N5.X", for: NSC_n5_class_map_Node.self)
    archiver.encode(NSC_n5_class_map_Node(name: "root"), forKey: NSKeyedArchiveRootObjectKey)
    archiver.finishEncoding()
    NSKeyedUnarchiver.setClass(NSC_n5_class_map_Node.self, forClassName: "probe.N5.X")
    let node = try? NSKeyedUnarchiver.unarchivedObject(ofClass: NSC_n5_class_map_Node.self, from: archiver.encodedData)
    let classMap = NSKeyedUnarchiver.`class`(forClassName: "probe.N5.X")
    NSKeyedUnarchiver.setClass(nil, forClassName: "probe.N5.X")
    r.record("name", node?.name)
    r.record("class_map_is_node", classMap.map { ObjectIdentifier($0) == ObjectIdentifier(NSC_n5_class_map_Node.self) })
    r.record("class_map_after_clear_is_nil", NSKeyedUnarchiver.`class`(forClassName: "probe.N5.X") == nil)
}
