// SPDX-License-Identifier: Apache-2.0
// keyed archive of NSIndexPath, as a property list.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_ns_archive_layout(_ r: Recorder) {
    func plain(_ v: Any) -> Any {
        if let d = v as? [String: Any] { var o: [String: Any] = [:]; for (k, x) in d { o[k] = plain(x) }; return o }
        if let a = v as? [Any] { return a.map { plain($0) } }
        if let d = v as? Data { return "data:" + d.map { String($0) }.joined(separator: ",") }
        if let n = v as? NSNumber { return String(describing: n) }
        if v is String { return v }
        return String(describing: v)
    }
    func dump(_ o: NSIndexPath) -> String {
        let data = try! NSKeyedArchiver.archivedData(withRootObject: o, requiringSecureCoding: true)
        let plist = try! PropertyListSerialization.propertyList(from: data, options: [], format: nil) as! [String: Any]
        let objs = (plist["$objects"] as! [Any]).map { plain($0) }
        let json = try! JSONSerialization.data(withJSONObject: objs, options: [.sortedKeys])
        return String(decoding: json, as: UTF8.self)
    }
    r.record("empty", dump(NSIndexPath()))
    r.record("single", dump(NSIndexPath(index: 5)))
    r.record("two", dump(NSIndexPath(indexes: [1, 2], length: 2)))
    r.record("three", dump(NSIndexPath(indexes: [1, 2, 3], length: 3)))
    r.record("extremes", dump(NSIndexPath(indexes: [-1, Int.max], length: 2)))
}
