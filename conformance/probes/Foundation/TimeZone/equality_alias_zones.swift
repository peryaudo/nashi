// SPDX-License-Identifier: Apache-2.0
// U21.
import Foundation
import ProbeKit

private func timeZonePair(_ r: Recorder, _ label: String, _ a: TimeZone, _ b: TimeZone) {
    r.record("\(label).equal", a == b)
    r.record("\(label).hash", a.hashValue == b.hashValue)
}

func probe_Foundation_TimeZone_equality_alias_zones(_ r: Recorder) {
    timeZonePair(r, "calcutta", TimeZone(identifier: "Asia/Calcutta")!, TimeZone(identifier: "Asia/Kolkata")!)
    timeZonePair(r, "eastern", TimeZone(identifier: "US/Eastern")!, TimeZone(identifier: "America/New_York")!)
    timeZonePair(r, "pacific", TimeZone(identifier: "PST")!, TimeZone(identifier: "America/Los_Angeles")!)
}
