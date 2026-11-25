// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_init_instances_independent(_ r: Recorder) {
    let first = ISO8601DateFormatter()
    let second = ISO8601DateFormatter()
    first.formatOptions = [.withYear]
    first.timeZone = TimeZone(identifier: "Asia/Tokyo")!
    r.record("secondOptionsUnchanged", second.formatOptions == ISO8601DateFormatter().formatOptions)
    r.record("secondZone", second.timeZone?.identifier)
    r.record("secondString", second.string(from: Date(timeIntervalSinceReferenceDate: 487526400)))
}
