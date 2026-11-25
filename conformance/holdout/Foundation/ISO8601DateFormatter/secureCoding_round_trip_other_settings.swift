// SPDX-License-Identifier: Apache-2.0
// Same behavior as the public probe secureCoding_round_trip, with other inputs.
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_secureCoding_round_trip_other_settings(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "Asia/Kolkata")!
    f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
    var archived = false
    var decoded: ISO8601DateFormatter?
    if let data = try? NSKeyedArchiver.archivedData(withRootObject: f, requiringSecureCoding: true) {
        archived = true
        decoded = try? NSKeyedUnarchiver.unarchivedObject(ofClass: ISO8601DateFormatter.self, from: data)
    }
    let date = Date(timeIntervalSinceReferenceDate: 594635415.25)
    r.record("archived", archived)
    r.record("decoded", decoded != nil)
    r.record("text", decoded?.string(from: date))
}
