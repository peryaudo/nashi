// SPDX-License-Identifier: Apache-2.0
// B2: whether one URL value bridges to one object.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_b2_same_value(_ r: Recorder) {
    guard let u = URL(string: "http://example.com/a") else {
        r.record("unwrapped_u", false)
        return
    }
    let first = u as NSURL
    let second = u as NSURL
    r.record("same", first === second)
}
