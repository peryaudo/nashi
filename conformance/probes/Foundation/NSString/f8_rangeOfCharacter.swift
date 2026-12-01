// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_f8_rangeOfCharacter(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func big(_ v: Int) -> Any { v > -(1 << 53) && v < (1 << 53) ? v : String(v) }
    func rng(_ x: NSRange) -> [Any] { x.location == NSNotFound ? [true, "NSNotFound", big(x.length)] : [false, big(x.location), big(x.length)] }
    let s = ns("hello world")
    let set = CharacterSet(charactersIn: "ol")
    r.record("first", rng(s.rangeOfCharacter(from: set)))
    r.record("backwards", rng(s.rangeOfCharacter(from: set, options: .backwards)))
    r.record("anchored_hit", rng(ns("lemon").rangeOfCharacter(from: set, options: .anchored)))
    r.record("anchored_miss", rng(s.rangeOfCharacter(from: set, options: .anchored)))
    r.record("anchored_backwards", [rng(ns("hello").rangeOfCharacter(from: set, options: [.anchored, .backwards])), rng(ns("help").rangeOfCharacter(from: set, options: [.anchored, .backwards]))])
    r.record("range_excludes_first", rng(s.rangeOfCharacter(from: set, options: [], range: NSRange(location: 5, length: 6))))
    r.record("empty_range", rng(s.rangeOfCharacter(from: set, options: [], range: NSRange(location: 2, length: 0))))
    r.record("empty_receiver", rng(ns("").rangeOfCharacter(from: set)))
    r.record("empty_set", rng(s.rangeOfCharacter(from: CharacterSet())))
}
