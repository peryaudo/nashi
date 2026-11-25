// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_coding_round_trip_default_formatter(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    var decoded: ISO8601DateFormatter?
    if let data = try? NSKeyedArchiver.archivedData(withRootObject: f, requiringSecureCoding: false),
       let unarchiver = try? NSKeyedUnarchiver(forReadingFrom: data) {
        unarchiver.requiresSecureCoding = false
        decoded = unarchiver.decodeObject(forKey: NSKeyedArchiveRootObjectKey) as? ISO8601DateFormatter
    }
    let date = Date(timeIntervalSinceReferenceDate: 487526400)
    r.record("optionsEqual", decoded.map { $0.formatOptions == f.formatOptions })
    r.record("zoneOffset", decoded?.timeZone?.secondsFromGMT(for: date))
    r.record("text", decoded?.string(from: date))
}
