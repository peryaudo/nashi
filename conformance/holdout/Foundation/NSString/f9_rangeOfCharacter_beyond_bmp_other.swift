// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_f9_rangeOfCharacter_beyond_bmp_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func big(_ v: Int) -> Any { v > -(1 << 53) && v < (1 << 53) ? v : String(v) }
    func rng(_ x: NSRange) -> [Any] { x.location == NSNotFound ? [true, "NSNotFound", big(x.length)] : [false, big(x.location), big(x.length)] }
    let s = ns("xy\u{1F44D}\u{1F44D}")
    let face = CharacterSet(charactersIn: "\u{1F44D}")
    r.record("face", [rng(s.rangeOfCharacter(from: face)), rng(s.rangeOfCharacter(from: face, options: .backwards))])
    let d = ns("zo\u{301}")
    r.record("decomposed_vs_precomposed", rng(d.rangeOfCharacter(from: CharacterSet(charactersIn: "\u{F3}"))))
    r.record("decomposed_vs_mark", rng(d.rangeOfCharacter(from: CharacterSet(charactersIn: "\u{301}"))))
}
