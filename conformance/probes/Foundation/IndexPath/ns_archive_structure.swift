// SPDX-License-Identifier: Apache-2.0
// keys and element kinds of the keyed archive of NSIndexPath.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_ns_archive_structure(_ r: Recorder) {
    func kind(_ v: Any) -> String {
        if let d = v as? [String: Any] { return "dict:" + d.keys.sorted().joined(separator: ",") }
        if v is Data { return "data" }
        if v is String { return "string" }
        if v is [Any] { return "array" }
        return "scalar"
    }
    func dump(_ o: NSIndexPath) -> [String: Any] {
        let data = try! NSKeyedArchiver.archivedData(withRootObject: o, requiringSecureCoding: true)
        let plist = try! PropertyListSerialization.propertyList(from: data, options: [], format: nil) as! [String: Any]
        let objs = plist["$objects"] as! [Any]
        let top = plist["$top"] as! [String: Any]
        return ["topKeys": top.keys.sorted(), "plistKeys": plist.keys.sorted(), "kinds": objs.map { kind($0) }, "count": objs.count]
    }
    r.record("empty", dump(NSIndexPath()))
    r.record("single", dump(NSIndexPath(index: 5)))
    r.record("two", dump(NSIndexPath(indexes: [1, 2], length: 2)))
    r.record("three", dump(NSIndexPath(indexes: [1, 2, 3], length: 3)))
}
