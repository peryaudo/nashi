// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_l10_init_string_keeps_decomposed_other(_ r: Recorder) {
    func units(_ x: NSString) -> [Int] { (0..<x.length).map { Int(x.character(at: $0)) } }
    let x = NSString(string: "Ao\u{308}")
    r.record("units", units(x))
}
