// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_c10_isEqual_to_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    r.record("equal", ns("q r").isEqual(to: "q r"))
    r.record("case", ns("Xy").isEqual(to: "xy"))
    r.record("spellings", ns("A\u{30A}").isEqual(to: "\u{C5}"))
    let m = NSMutableString(string: "\u{1F600}!")
    let i = ns("\u{1F600}!")
    r.record("mutable_vs_immutable", [i.isEqual(to: m as String), m.isEqual(to: i as String), i.isEqual(m), m.isEqual(i)])
    r.record("empty", ns("").isEqual(to: ""))
}
