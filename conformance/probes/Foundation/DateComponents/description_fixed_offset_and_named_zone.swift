// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_description_fixed_offset_and_named_zone(_ r: Recorder) {
    let zones: [(String, TimeZone)] = [
        ("plus", TimeZone(secondsFromGMT: 19800)!),
        ("minus", TimeZone(secondsFromGMT: -28800)!),
        ("tokyo", TimeZone(identifier: "Asia/Tokyo")!),
        ("newYork", TimeZone(identifier: "America/New_York")!),
    ]
    for (k, z) in zones {
        let c = DateComponents(timeZone: z, year: 2024)
        r.record("\(k)Description", c.description)
        r.record("\(k)Debug", c.debugDescription)
        let m = Mirror(reflecting: c)
        r.record("\(k)Mirror", m.children.map { "\($0.label ?? "nil")=\(String(describing: $0.value))" }.joined(separator: "|"))
    }
}
