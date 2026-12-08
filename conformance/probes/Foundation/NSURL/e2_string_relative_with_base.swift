// SPDX-License-Identifier: Apache-2.0
// E2: dataRepresentation of a relative URL with a base made from a string.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_e2_string_relative_with_base(_ r: Recorder) {
    func bytes(_ d: Data) -> [Int] { d.map { Int($0) } }
    guard let base = URL(string: "http://example.com/a/") else {
        r.record("unwrapped_base", false)
        return
    }
    guard let n = NSURL(string: "c/d?e", relativeTo: base) else {
        r.record("unwrapped_n", false)
        return
    }
    r.record("bytes", bytes(n.dataRepresentation))
}
