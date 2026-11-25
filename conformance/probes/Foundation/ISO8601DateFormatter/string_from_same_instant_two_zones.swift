// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_string_from_same_instant_two_zones(_ r: Recorder) {
    let east = ISO8601DateFormatter()
    east.timeZone = TimeZone(identifier: "Asia/Tokyo")!
    let west = ISO8601DateFormatter()
    west.timeZone = TimeZone(identifier: "America/Los_Angeles")!
    let date = Date(timeIntervalSinceReferenceDate: 487526400)
    r.record("east", east.string(from: date))
    r.record("west", west.string(from: date))
}
