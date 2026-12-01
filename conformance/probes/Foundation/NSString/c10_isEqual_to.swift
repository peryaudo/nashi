// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_c10_isEqual_to(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    r.record("equal", ns("abc").isEqual(to: "abc"))
    r.record("case", ns("abc").isEqual(to: "ABC"))
    r.record("spellings", ns("\u{E9}").isEqual(to: "e\u{301}"))
    let m = NSMutableString(string: "abc")
    let i = ns("abc")
    r.record("mutable_vs_immutable", [i.isEqual(to: m as String), m.isEqual(to: i as String), i.isEqual(m), m.isEqual(i)])
    r.record("empty", ns("").isEqual(to: ""))
}
