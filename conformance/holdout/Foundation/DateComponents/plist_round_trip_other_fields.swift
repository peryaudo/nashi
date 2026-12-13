// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_plist_round_trip_other_fields(_ r: Recorder) {
    let c = DateComponents(minute: -7, weekdayOrdinal: 3, quarter: 1, weekOfMonth: 2)
    let enc = PropertyListEncoder()
    enc.outputFormat = .binary
    let data = try! enc.encode(c)
    let b = try! PropertyListDecoder().decode(DateComponents.self, from: data)
    r.record("fields", [b.minute, b.weekdayOrdinal, b.quarter, b.weekOfMonth].map { $0.map { String($0) } ?? "nil" })
    r.record("hourNil", b.hour == nil)
    r.record("equal", b == c)
}
