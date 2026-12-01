// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_c13_hasPrefix_hasSuffix(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let s = ns("hello")
    r.record("prefix", [s.hasPrefix("he"), s.hasPrefix("lo"), s.hasPrefix(""), ns("").hasPrefix(""), s.hasPrefix("hello"), s.hasPrefix("hello!"), s.hasPrefix("HE")])
    r.record("suffix", [s.hasSuffix("lo"), s.hasSuffix("he"), s.hasSuffix(""), ns("").hasSuffix(""), s.hasSuffix("hello"), s.hasSuffix("!hello"), s.hasSuffix("LO")])
    let d = ns("e\u{301}x")
    r.record("decomposed_prefix", [d.hasPrefix("e"), d.hasPrefix("\u{E9}")])
    let p = ns("x\u{E9}")
    r.record("precomposed_suffix", [p.hasSuffix("e\u{301}"), ns("xe\u{301}").hasSuffix("\u{301}")])
}
