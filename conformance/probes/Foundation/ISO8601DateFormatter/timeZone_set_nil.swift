// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_timeZone_set_nil(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "Asia/Tokyo")!
    f.timeZone = nil
    r.record("isNil", f.timeZone == nil)
    r.record("secondsFromGMT", f.timeZone?.secondsFromGMT(for: Date(timeIntervalSinceReferenceDate: 487526400)))
    r.record("text", f.string(from: Date(timeIntervalSinceReferenceDate: 487526400)))
}
