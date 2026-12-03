// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a11_capitalized_ascii_sweep_xy_h(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func u16(_ s: String) -> [Int] { s.utf16.map { Int($0) } }
    func sc(_ u: Int) -> String { String(Character(Unicode.Scalar(UInt32(u))!)) }
    var out: [[Int]] = []
    for c in 0x20...0x7E {
        out.append(u16(ns("x" + sc(c) + "y").capitalized))
    }
    r.record("units", out)
}
