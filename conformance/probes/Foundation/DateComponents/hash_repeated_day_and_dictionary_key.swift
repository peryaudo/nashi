// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_hash_repeated_day_and_dictionary_key(_ r: Recorder) {
    let a = DateComponents(day: 3)
    var d: [DateComponents: String] = [:]
    d[a] = "one"
    d[DateComponents(day: 3)] = "two"
    r.record("count", d.count)
    r.record("value", d[a])
    r.record("missing", d[DateComponents(day: 4)])
}
