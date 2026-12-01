// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_f9_rangeOfCharacter_beyond_bmp(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func big(_ v: Int) -> Any { v > -(1 << 53) && v < (1 << 53) ? v : String(v) }
    func rng(_ x: NSRange) -> [Any] { x.location == NSNotFound ? [true, "NSNotFound", big(x.length)] : [false, big(x.location), big(x.length)] }
    let s = ns("a\u{1F600}b")
    let face = CharacterSet(charactersIn: "\u{1F600}")
    r.record("face", [rng(s.rangeOfCharacter(from: face)), rng(s.rangeOfCharacter(from: face, options: .backwards))])
    let d = ns("u\u{308}x")
    r.record("decomposed_vs_precomposed", rng(d.rangeOfCharacter(from: CharacterSet(charactersIn: "\u{FC}"))))
    r.record("decomposed_vs_mark", rng(d.rangeOfCharacter(from: CharacterSet(charactersIn: "\u{308}"))))
}
