// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_hash_matches_nsobject_hash(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "Europe/Paris")!
    f.formatOptions = [.withYear, .withWeekOfYear, .withDay, .withDashSeparatorInDate]
    var hasher = Hasher()
    hasher.combine(f)
    var other = Hasher()
    other.combine(f)
    r.record("hashValueStable", f.hashValue == f.hashValue)
    r.record("hasherStable", hasher.finalize() == other.finalize())
    r.record("hashValueEqualsHash", f.hashValue == f.hash)
}
