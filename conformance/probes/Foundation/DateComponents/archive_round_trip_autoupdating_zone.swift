// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_archive_round_trip_autoupdating_zone(_ r: Recorder) {
    let n = NSDateComponents()
    n.timeZone = TimeZone.autoupdatingCurrent
    n.year = 2024
    let data = try! NSKeyedArchiver.archivedData(withRootObject: n, requiringSecureCoding: true)
    let back = try! NSKeyedUnarchiver.unarchivedObject(ofClass: NSDateComponents.self, from: data)!
    r.record("hasZone", back.timeZone != nil)
    r.record("sameIdentifierAsCurrent", back.timeZone?.identifier == TimeZone.current.identifier)
    r.record("year", back.year)
}
