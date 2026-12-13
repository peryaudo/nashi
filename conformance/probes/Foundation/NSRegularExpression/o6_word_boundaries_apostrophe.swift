// SPDX-License-Identifier: Apache-2.0
// O6: useUnicodeWordBoundaries.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_o6_word_boundaries_apostrophe(_ r: Recorder) {
    func rg(_ x: NSRange) -> String { x.location == NSNotFound ? "{NSNotFound, \(x.length)}" : "{\(x.location), \(x.length)}" }
    func full(_ s: String) -> NSRange { NSRange(location: 0, length: s.utf16.count) }
    func mk(_ p: String, _ o: NSRegularExpression.Options = []) -> NSRegularExpression? { try? NSRegularExpression(pattern: p, options: o) }
    func ms(_ p: String, _ s: String, _ o: NSRegularExpression.Options = []) -> [String] {
        guard let re = mk(p, o) else { return ["not created"] }
        return re.matches(in: s, range: full(s)).map { rg($0.range) }
    }
    let s = "can't stop"
    r.record("words", ms(#"\b\w+\b"#, s))
    r.record("words_unicode", ms(#"\b\w+\b"#, s, .useUnicodeWordBoundaries))
    r.record("boundaries", ms(#"\b"#, s))
    r.record("boundaries_unicode", ms(#"\b"#, s, .useUnicodeWordBoundaries))
}
