// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_k11_substring_bridge_other(_ r: Recorder) {
    func units(_ x: NSString) -> [Int] { (0..<x.length).map { Int(x.character(at: $0)) } }
    let text = "caf\u{E9} au lait"
    let sub = text.dropFirst(2).prefix(4)
    let x = sub as NSString
    r.record("units", units(x))
    r.record("length", x.length)
}
