// SPDX-License-Identifier: Apache-2.0
// P12: baseURL of a URL whose base is itself relative.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_p12_base_relative(_ r: Recorder) {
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
    r.record("base_relativeString", n.baseURL?.relativeString)
    r.record("base_absoluteString", n.baseURL?.absoluteString)
    r.record("base_baseURL_isNil", n.baseURL.map { $0.baseURL == nil })
}
