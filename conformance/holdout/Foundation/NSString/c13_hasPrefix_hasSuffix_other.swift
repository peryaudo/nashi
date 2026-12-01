// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_c13_hasPrefix_hasSuffix_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let s = ns("world")
    r.record("prefix", [s.hasPrefix("wo"), s.hasPrefix("ld"), s.hasPrefix(""), ns("").hasPrefix(""), s.hasPrefix("world"), s.hasPrefix("world!"), s.hasPrefix("WO")])
    r.record("suffix", [s.hasSuffix("ld"), s.hasSuffix("wo"), s.hasSuffix(""), ns("").hasSuffix(""), s.hasSuffix("world"), s.hasSuffix("!world"), s.hasSuffix("LD")])
    let d = ns("a\u{30A}y")
    r.record("decomposed_prefix", [d.hasPrefix("a"), d.hasPrefix("\u{E5}")])
    let p = ns("y\u{E5}")
    r.record("precomposed_suffix", [p.hasSuffix("a\u{30A}"), ns("ya\u{30A}").hasSuffix("\u{30A}")])
}
