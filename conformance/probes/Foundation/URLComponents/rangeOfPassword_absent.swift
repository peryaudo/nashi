// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_rangeOfPassword_absent(_ r: Recorder) {
    guard let c = URLComponents(string: "http://u@example.com/") else {
        r.record("parsed", false)
        return
    }
    let s = c.string ?? ""
    let span: (Range<String.Index>?) -> [Int]? = { range in
        range.map { [s.utf16.distance(from: s.startIndex, to: $0.lowerBound), s.utf16.distance(from: s.startIndex, to: $0.upperBound)] }
    }
    r.record("string", c.string)
    r.record("range", span(c.rangeOfPassword))
}
