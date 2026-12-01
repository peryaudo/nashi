// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_b5_bridge_identity_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let ns40 = ns(String(repeating: "abcdefgh", count: 6))
    let viaString = (ns40 as String) as NSString
    r.record("object_round_trip_identical", viaString === ns40)
    var built = ""
    for i in 0..<64 { built += String(i % 7) }
    let first = built as NSString
    let second = built as NSString
    r.record("two_conversions_identical", first === second)
    withExtendedLifetime([ns40, viaString, first, second]) {}
}
