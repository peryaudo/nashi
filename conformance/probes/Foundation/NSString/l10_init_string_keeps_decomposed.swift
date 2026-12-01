// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_l10_init_string_keeps_decomposed(_ r: Recorder) {
    func units(_ x: NSString) -> [Int] { (0..<x.length).map { Int(x.character(at: $0)) } }
    let x = NSString(string: "cafe\u{301}")
    r.record("units", units(x))
}
