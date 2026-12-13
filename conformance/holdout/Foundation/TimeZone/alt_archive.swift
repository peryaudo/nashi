// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_alt_archive(_ r: Recorder) {
    for (label, zone) in [("paris", NSTimeZone(name: "Europe/Paris")!), ("offset", NSTimeZone(forSecondsFromGMT: 20700))] {
        let data = try! NSKeyedArchiver.archivedData(withRootObject: zone, requiringSecureCoding: false)
        let plist = try! PropertyListSerialization.propertyList(from: data, options: [], format: nil)
        let objects = (plist as! [String: Any])["$objects"] as! [Any]
        r.record("\(label).strings", objects.compactMap { $0 as? String })
        let back = try! NSKeyedUnarchiver.unarchivedObject(ofClass: NSTimeZone.self, from: data)!
        r.record("\(label).name", back.name)
        r.record("\(label).equal", back.isEqual(to: zone as TimeZone))
    }
}
