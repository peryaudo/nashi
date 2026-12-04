// SPDX-License-Identifier: Apache-2.0
// N2: with only the class mapping "probe.N2.only", whether the archive holds that name.
import Foundation
import ProbeKit

final class NSC_n2_class_mapping_alone_Node: NSObject, NSSecureCoding {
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

func probe_Foundation_NSCoding_n2_class_mapping_alone(_ r: Recorder) {
    NSKeyedArchiver.setClassName("probe.N2.only", for: NSC_n2_class_mapping_alone_Node.self)
    let archiver = NSKeyedArchiver(requiringSecureCoding: true)
    archiver.encode(NSC_n2_class_mapping_alone_Node(name: "n"), forKey: "n")
    archiver.finishEncoding()
    NSKeyedArchiver.setClassName(nil, for: NSC_n2_class_mapping_alone_Node.self)
    r.record("has_class_name", classNames(archiver.encodedData).contains("probe.N2.only"))
}
