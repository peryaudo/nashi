// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_l1_length_literal(_ r: Recorder) {
    let a: NSString = ""
    let b: NSString = "abc"
    let c: NSString = "\u{E9}"
    let d: NSString = "e\u{301}"
    let e: NSString = "\u{1F600}"
    let f: NSString = "\u{1F1EF}\u{1F1F5}"
    let g: NSString = "\u{1F468}\u{200D}\u{1F469}\u{200D}\u{1F467}"
    let h: NSString = "a\u{0}b"
    r.record("lengths", [a.length, b.length, c.length, d.length, e.length, f.length, g.length, h.length])
}
