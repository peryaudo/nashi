// SPDX-License-Identifier: Apache-2.0
// C2: NSURL(string:) against URL(string:) for one input.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_c2_space_in_path_other(_ r: Recorder) {
    func absText(_ n: NSURL?) -> String? {
        guard let n else { return nil }
        let s: String? = n.absoluteString
        return s
    }
    let text = "https://example.org/x y z"
    let n = NSURL(string: text)
    let u = URL(string: text)
    r.record("nsurl_isNil", n == nil)
    r.record("nsurl_absoluteString", absText(n))
    r.record("url_isNil", u == nil)
    r.record("url_absoluteString", u?.absoluteString)
}
