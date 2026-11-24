// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_rangeOfPath_non_ascii_before(_ r: Recorder) {
    var c = URLComponents()
    c.scheme = "http"
    c.host = "example.com"
    c.user = "\u{E9}"
    c.path = "/p"
    let s = c.string ?? ""
    let span: (Range<String.Index>?) -> [Int]? = { range in
        range.map { [s.utf16.distance(from: s.startIndex, to: $0.lowerBound), s.utf16.distance(from: s.startIndex, to: $0.upperBound)] }
    }
    r.record("string", c.string)
    r.record("range", span(c.rangeOfPath))
}
