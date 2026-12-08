// SPDX-License-Identifier: Apache-2.0
// B2: an object bridged before a URL value changes keeps the old text.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_b2_after_mutation(_ r: Recorder) {
    func absText(_ n: NSURL?) -> String? {
        guard let n else { return nil }
        let s: String? = n.absoluteString
        return s
    }
    var v = URL(string: "http://example.com/a")!
    let earlier = v as NSURL
    v.append(path: "b")
    let later = v as NSURL
    r.record("earlier_absoluteString", absText(earlier))
    r.record("later_absoluteString", absText(later))
    r.record("same", earlier === later)
}
