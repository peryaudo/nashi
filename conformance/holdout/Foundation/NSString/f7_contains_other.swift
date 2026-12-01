// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_f7_contains_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let s = ns("a-b-c")
    r.record("cases", [s.contains("-b-"), s.contains("bc"), s.contains("a-b-c"), s.contains("-a-b-c"), s.contains("B")])
    r.record("spellings", [ns("ma\u{F1}ana").contains("n\u{303}"), ns("man\u{303}ana").contains("\u{F1}")])
}
