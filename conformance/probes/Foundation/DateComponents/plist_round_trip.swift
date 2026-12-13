// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_plist_round_trip(_ r: Recorder) {
    let enc = PropertyListEncoder()
    enc.outputFormat = .binary
    var c = DateComponents(year: 2024, month: 3, day: 10)
    c.isLeapMonth = true
    let back = try! PropertyListDecoder().decode(DateComponents.self, from: try! enc.encode(c))
    r.record("equal", back == c)
    r.record("leap", back.isLeapMonth)
}
