// SPDX-License-Identifier: Apache-2.0
// U21.
import Foundation
import ProbeKit

private func timeZonePair(_ r: Recorder, _ label: String, _ a: TimeZone, _ b: TimeZone) {
    r.record("\(label).equal", a == b)
    r.record("\(label).hash", a.hashValue == b.hashValue)
}

func probe_Foundation_TimeZone_equality_zero_and_offset_zones(_ r: Recorder) {
    let gmt = TimeZone(identifier: "GMT")!
    timeZonePair(r, "gmtUtc", gmt, TimeZone(identifier: "UTC")!)
    timeZonePair(r, "gmtSeconds", gmt, TimeZone(secondsFromGMT: 0)!)
    timeZonePair(r, "gmtStatic", gmt, .gmt)
    timeZonePair(r, "hourSeconds", TimeZone(identifier: "GMT+0100")!, TimeZone(secondsFromGMT: 3600)!)
    timeZonePair(r, "hourOneMore", TimeZone(identifier: "GMT+0100")!, TimeZone(secondsFromGMT: 3601)!)
}
