// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_f7_contains(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let s = ns("hello world")
    r.record("cases", [s.contains("lo w"), s.contains("xyz"), s.contains("hello world"), s.contains("hello world!"), s.contains("WORLD")])
    r.record("spellings", [ns("caf\u{E9}!").contains("e\u{301}"), ns("cafe\u{301}!").contains("\u{E9}")])
}
