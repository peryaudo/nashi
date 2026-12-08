// SPDX-License-Identifier: Apache-2.0
// C4: init(string:encodingInvalidCharacters: false) for one input.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_c4_escape_beside_space_false_other(_ r: Recorder) {
    func absText(_ n: NSURL?) -> String? {
        guard let n else { return nil }
        let s: String? = n.absoluteString
        return s
    }
    let n = NSURL(string: "http://example.org/%41 z", encodingInvalidCharacters: false)
    r.record("isNil", n == nil)
    r.record("absoluteString", absText(n))
}
