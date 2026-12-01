// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_l2_character_at_pair_and_nul_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let thumb = ns("\u{1F44D}")
    r.record("face", [Int(thumb.character(at: 0)), Int(thumb.character(at: 1))])
    let nul = ns("\u{0}z")
    r.record("nul", [Int(nul.character(at: 0)), Int(nul.character(at: 1))])
}
