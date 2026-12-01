// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_b5_bridge_identity(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let ns40 = ns(String(repeating: "0123456789", count: 4))
    let viaString = (ns40 as String) as NSString
    r.record("object_round_trip_identical", viaString === ns40)
    var built = ""
    for i in 0..<40 { built += String(i % 10) }
    let first = built as NSString
    let second = built as NSString
    r.record("two_conversions_identical", first === second)
    withExtendedLifetime([ns40, viaString, first, second]) {}
}
