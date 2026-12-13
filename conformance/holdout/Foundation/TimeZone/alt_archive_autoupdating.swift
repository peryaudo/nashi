// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_alt_archive_autoupdating(_ r: Recorder) {
    let data = try! NSKeyedArchiver.archivedData(withRootObject: [NSTimeZone.local as NSTimeZone, NSTimeZone(name: "UTC")!] as NSArray, requiringSecureCoding: true)
    let plist = try! PropertyListSerialization.propertyList(from: data, options: [], format: nil)
    let objects = (plist as! [String: Any])["$objects"] as! [Any]
    r.record("strings", objects.compactMap { $0 as? String })
    let back = try! NSKeyedUnarchiver.unarchivedObject(ofClasses: [NSArray.self, NSTimeZone.self], from: data) as! [NSTimeZone]
    r.record("names", back.map(\.name))
    r.record("firstAutoupdating", (back[0] as TimeZone) == TimeZone.autoupdatingCurrent)
}
