// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_rangeOfFragment_after_setters(_ r: Recorder) {
    var c = URLComponents()
    c.scheme = "https"
    c.user = "user"
    c.password = "pass"
    c.host = "example.com"
    c.port = 8443
    c.path = "/a/b c"
    c.query = "q=1&r=two words"
    c.fragment = "frag/x"
    let s = c.string ?? ""
    let span: (Range<String.Index>?) -> [Int]? = { range in
        range.map { [s.utf16.distance(from: s.startIndex, to: $0.lowerBound), s.utf16.distance(from: s.startIndex, to: $0.upperBound)] }
    }
    r.record("string", c.string)
    r.record("range", span(c.rangeOfFragment))
}
