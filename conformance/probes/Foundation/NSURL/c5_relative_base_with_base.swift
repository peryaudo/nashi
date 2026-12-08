// SPDX-License-Identifier: Apache-2.0
// C5: a base that is itself relative with a base of its own.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_c5_relative_base_with_base(_ r: Recorder) {
    func absText(_ n: NSURL?) -> String? {
        guard let n else { return nil }
        let s: String? = n.absoluteString
        return s
    }
    guard let root = URL(string: "http://example.com/a/") else {
        r.record("unwrapped_root", false)
        return
    }
    guard let middle = URL(string: "b/", relativeTo: root) else {
        r.record("unwrapped_middle", false)
        return
    }
    guard let n = NSURL(string: "c", relativeTo: middle) else {
        r.record("unwrapped_n", false)
        return
    }
    r.record("relativeString", n.relativeString)
    r.record("absoluteString", absText(n))
    r.record("base_relativeString", n.baseURL?.relativeString)
    r.record("base_absoluteString", n.baseURL?.absoluteString)
    r.record("base_baseURL_isNil", n.baseURL.map { $0.baseURL == nil })
}
