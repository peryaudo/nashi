// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_l2_character_at_pair_and_nul(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let face = ns("\u{1F600}")
    r.record("face", [Int(face.character(at: 0)), Int(face.character(at: 1))])
    let nul = ns("a\u{0}b")
    r.record("nul", [Int(nul.character(at: 0)), Int(nul.character(at: 1)), Int(nul.character(at: 2))])
}
