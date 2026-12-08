// SPDX-License-Identifier: Apache-2.0
// B2: whether a copy of a URL value bridges to the same object.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_b2_copy(_ r: Recorder) {
    guard let u = URL(string: "http://example.com/a") else {
        r.record("unwrapped_u", false)
        return
    }
    let v = u
    let first = u as NSURL
    let second = v as NSURL
    r.record("same", first === second)
}
