// SPDX-License-Identifier: Apache-2.0
// B2: whether two URL values made separately bridge to one object.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_b2_separate(_ r: Recorder) {
    guard let u = URL(string: "http://example.com/a") else {
        r.record("unwrapped_u", false)
        return
    }
    guard let v = URL(string: "http://example.com/a") else {
        r.record("unwrapped_v", false)
        return
    }
    let first = u as NSURL
    let second = v as NSURL
    r.record("same", first === second)
    r.record("isEqual", first.isEqual(second))
}
