// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_archive_round_trip_fixed_offset_zone(_ r: Recorder) {
    let n = NSDateComponents()
    n.timeZone = TimeZone(secondsFromGMT: 19800)!
    n.year = 2024
    let data = try! NSKeyedArchiver.archivedData(withRootObject: n, requiringSecureCoding: true)
    let back = try! NSKeyedUnarchiver.unarchivedObject(ofClass: NSDateComponents.self, from: data)!
    r.record("zoneId", back.timeZone?.identifier)
    r.record("zoneOffset", back.timeZone?.secondsFromGMT(for: Date(timeIntervalSince1970: 0)))
    r.record("equal", back.isEqual(n))
}
