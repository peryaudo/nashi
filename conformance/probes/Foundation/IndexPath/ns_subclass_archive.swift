// SPDX-License-Identifier: Apache-2.0
// a subclass archived and read as NSIndexPath.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_ns_subclass_archive(_ r: Recorder) {
    final class IPSub: NSIndexPath, @unchecked Sendable {}
    let o = IPSub(indexes: [1, 2], length: 2)
    let archived = try? NSKeyedArchiver.archivedData(withRootObject: o, requiringSecureCoding: false)
    r.record("archived", archived != nil)
    guard let data = archived else { return }
    let plist = try? PropertyListSerialization.propertyList(from: data, options: [], format: nil) as? [String: Any]
    let objs = (plist?["$objects"] as? [Any]) ?? []
    var classNames: [String] = []
    for x in objs { if let d = x as? [String: Any], let n = d["$classname"] as? String { classNames.append(n) } }
    let runtimeName = NSStringFromClass(IPSub.self)
    r.record("classNameMatchesRuntime", classNames.contains(runtimeName))
    r.record("classNameCount", classNames.count)
    r.record("classNameEndsWithIPSub", classNames.contains { $0.hasSuffix("IPSub") })
    let back = try? NSKeyedUnarchiver.unarchivedObject(ofClasses: [NSIndexPath.self, IPSub.self], from: data)
    r.record("decoded", back != nil)
    r.record("indexes", (back as? NSIndexPath).map { Array($0 as IndexPath) })
}
