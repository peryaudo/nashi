// SPDX-License-Identifier: Apache-2.0
// E2: dataRepresentation of a string with a non-ASCII character.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_e2_string_nonascii(_ r: Recorder) {
    func bytes(_ d: Data) -> [Int] { d.map { Int($0) } }
    guard let n = NSURL(string: "http://example.com/\u{E9}") else {
        r.record("unwrapped_n", false)
        return
    }
    r.record("bytes", bytes(n.dataRepresentation))
    r.record("relativeString", n.relativeString)
}
