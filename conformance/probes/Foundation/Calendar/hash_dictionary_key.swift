// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_hash_dictionary_key(_ r: Recorder) {
    var a = Calendar(identifier: .gregorian)
    a.timeZone = TimeZone(identifier: "UTC")!
    a.locale = Locale(identifier: "en_US")
    var b = Calendar(identifier: .gregorian)
    b.timeZone = TimeZone(identifier: "UTC")!
    b.locale = Locale(identifier: "en_US")
    b.timeZone = TimeZone(identifier: "Asia/Tokyo")!
    var names: [Calendar: String] = [:]
    names[a] = "utc"
    names[b] = "tokyo"
    r.record("count", names.count)
    r.record("lookup", names[a])
}
