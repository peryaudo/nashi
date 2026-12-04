// SPDX-License-Identifier: Apache-2.0
// N2: as the public probe n2_instance_wins, with the instance mapping "probe.N2o.A" and the
// class mapping "probe.N2o.B" for one class: which name the archive holds.
import Foundation
import ProbeKit

final class NSC_n2_instance_wins_other_Node: NSObject, NSSecureCoding {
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

/// The $classname of every class dictionary in $objects, in order.
private func classNames(_ data: Data) -> [String] {
    guard let plist = try? PropertyListSerialization.propertyList(from: data, options: [], format: nil),
          let top = plist as? [String: Any], let objects = top["$objects"] as? [Any] else { return [] }
    return objects.compactMap { ($0 as? [String: Any])?["$classname"] as? String }
}

func probe_Foundation_NSCoding_n2_instance_wins_other(_ r: Recorder) {
    NSKeyedArchiver.setClassName("probe.N2o.B", for: NSC_n2_instance_wins_other_Node.self)
    let archiver = NSKeyedArchiver(requiringSecureCoding: true)
    archiver.setClassName("probe.N2o.A", for: NSC_n2_instance_wins_other_Node.self)
    archiver.encode(NSC_n2_instance_wins_other_Node(name: "m"), forKey: "n")
    archiver.finishEncoding()
    NSKeyedArchiver.setClassName(nil, for: NSC_n2_instance_wins_other_Node.self)
    let names = classNames(archiver.encodedData)
    r.record("has_instance_name", names.contains("probe.N2o.A"))
    r.record("has_class_name", names.contains("probe.N2o.B"))
}
