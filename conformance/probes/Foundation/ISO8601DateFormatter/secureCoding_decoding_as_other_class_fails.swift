// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_secureCoding_decoding_as_other_class_fails(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "Europe/Paris")!
    f.formatOptions = [.withYear, .withWeekOfYear, .withDay, .withDashSeparatorInDate]
    var archived = false
    var decodedAsDateFormatter = false
    if let data = try? NSKeyedArchiver.archivedData(withRootObject: f, requiringSecureCoding: true) {
        archived = true
        decodedAsDateFormatter = (try? NSKeyedUnarchiver.unarchivedObject(ofClass: DateFormatter.self, from: data)) != nil
    }
    r.record("archived", archived)
    r.record("decodedAsDateFormatter", decodedAsDateFormatter)
}
