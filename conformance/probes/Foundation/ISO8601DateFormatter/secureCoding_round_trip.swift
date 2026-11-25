// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_secureCoding_round_trip(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "Europe/Paris")!
    f.formatOptions = [.withYear, .withWeekOfYear, .withDay, .withDashSeparatorInDate]
    var archived = false
    var decoded: ISO8601DateFormatter?
    if let data = try? NSKeyedArchiver.archivedData(withRootObject: f, requiringSecureCoding: true) {
        archived = true
        decoded = try? NSKeyedUnarchiver.unarchivedObject(ofClass: ISO8601DateFormatter.self, from: data)
    }
    let date = Date(timeIntervalSinceReferenceDate: 487526400)
    r.record("archived", archived)
    r.record("decoded", decoded != nil)
    r.record("text", decoded?.string(from: date))
}
