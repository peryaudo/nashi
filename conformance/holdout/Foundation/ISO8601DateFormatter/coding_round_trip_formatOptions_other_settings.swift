// SPDX-License-Identifier: Apache-2.0
// Same behavior as the public probe coding_round_trip_formatOptions, with other inputs.
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_coding_round_trip_formatOptions_other_settings(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "Asia/Kolkata")!
    f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
    var decoded: ISO8601DateFormatter?
    if let data = try? NSKeyedArchiver.archivedData(withRootObject: f, requiringSecureCoding: false),
       let unarchiver = try? NSKeyedUnarchiver(forReadingFrom: data) {
        unarchiver.requiresSecureCoding = false
        decoded = unarchiver.decodeObject(forKey: NSKeyedArchiveRootObjectKey) as? ISO8601DateFormatter
    }
    r.record("decoded", decoded != nil)
    r.record("optionsEqual", decoded.map { $0.formatOptions == f.formatOptions })
}
