// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_search_bounded_backwards(_ r: Recorder) {
    let text = "0a1a2a"
    let set = CharacterSet(charactersIn: "a")
    let lower = text.index(text.startIndex, offsetBy: 1)
    let upper = text.index(text.startIndex, offsetBy: 4)
    let bounds = lower..<upper
    let range = text.rangeOfCharacter(from: set, options: .backwards, range: bounds)
    let reference = (text as NSString).rangeOfCharacter(
        from: set, options: .backwards, range: NSRange(bounds, in: text)
    )
    r.record("string", range.map { NSRange($0, in: text).location })
    r.record("reference", reference.location == NSNotFound ? nil : reference.location)
}
