// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_l2_character_at_nul(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let x = ns("a\u{0}b")
    r.record("units", [Int(x.character(at: 0)), Int(x.character(at: 1)), Int(x.character(at: 2))])
}
