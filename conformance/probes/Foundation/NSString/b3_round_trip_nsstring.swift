// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_b3_round_trip_nsstring(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func units(_ x: NSString) -> [Int] { (0..<x.length).map { Int(x.character(at: $0)) } }
    let x = ns("e\u{301}x")
    let back = (x as String) as NSString
    r.record("units", units(back))
    r.record("equal", units(back) == units(x))
}
