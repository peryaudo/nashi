// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_hash_dictionary_key(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "Europe/Paris")!
    f.formatOptions = [.withYear, .withWeekOfYear, .withDay, .withDashSeparatorInDate]
    let other = ISO8601DateFormatter()
    let table: [ISO8601DateFormatter: String] = [f: "first"]
    r.record("sameInstance", table[f])
    r.record("otherInstance", table[other])
}
