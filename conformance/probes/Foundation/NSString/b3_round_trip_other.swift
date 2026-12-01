// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_b3_round_trip_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func units(_ x: NSString) -> [Int] { (0..<x.length).map { Int(x.character(at: $0)) } }
    let texts: [String] = ["Zz", "\u{F1}", "n\u{303}", "\u{1F44D}\u{1F3FD}", "\u{0}"]
    r.record("string_round_trip", texts.map { (($0 as NSString) as String) == $0 })
    let objects = texts.map { ns($0) }
    r.record("object_round_trip", objects.map { units(($0 as String) as NSString) == units($0) })
}
