// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_l10_init_string_keeps_decomposed_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func units(_ x: NSString) -> [Int] { (0..<x.length).map { Int(x.character(at: $0)) } }
    r.record("units", [units(ns("\u{1100}\u{1161}")), units(ns("o\u{308}\u{304}"))])
}
