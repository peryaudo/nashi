// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_rangeOfFragment_full(_ r: Recorder) {
    guard let c = URLComponents(string: "https://user:pass@example.com:8443/a/b%20c?q=1&r=two%20words#frag%2Fx") else {
        r.record("parsed", false)
        return
    }
    let s = c.string ?? ""
    let span: (Range<String.Index>?) -> [Int]? = { range in
        range.map { [s.utf16.distance(from: s.startIndex, to: $0.lowerBound), s.utf16.distance(from: s.startIndex, to: $0.upperBound)] }
    }
    r.record("string", c.string)
    r.record("range", span(c.rangeOfFragment))
}
