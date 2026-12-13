// SPDX-License-Identifier: Apache-2.0
// byte payloads and strings inside the archive of NSIndexPath.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_ns_archive_payload_bytes(_ r: Recorder) {
    func payload(_ o: NSIndexPath) -> [String: Any] {
        let data = try! NSKeyedArchiver.archivedData(withRootObject: o, requiringSecureCoding: true)
        let plist = try! PropertyListSerialization.propertyList(from: data, options: [], format: nil) as! [String: Any]
        let objs = plist["$objects"] as! [Any]
        var bytes: [[Int]] = []
        var strings: [String] = []
        var classNames: [String] = []
        for x in objs {
            if let d = x as? Data { bytes.append(d.map { Int($0) }) }
            else if let s = x as? String { strings.append(s) }
            else if let d = x as? [String: Any] {
                if let n = d["$classname"] as? String { classNames.append(n) }
                for k in d.keys.sorted() where k.hasPrefix("NS.") { if let dd = d[k] as? Data { bytes.append(dd.map { Int($0) }) } }
            }
        }
        return ["bytes": bytes, "strings": strings, "classNames": classNames]
    }
    r.record("single", payload(NSIndexPath(index: 5)))
    r.record("two", payload(NSIndexPath(indexes: [1, 2], length: 2)))
    r.record("extremes", payload(NSIndexPath(indexes: [-1, Int.max], length: 2)))
}
