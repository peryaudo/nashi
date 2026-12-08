// SPDX-License-Identifier: Apache-2.0
// K4: == between two NSURL values builds.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_k4_equal_operator_builds(_ r: Recorder) {
    guard let a = NSURL(string: "http://example.com/a") else {
        r.record("unwrapped_a", false)
        return
    }
    guard let b = NSURL(string: "http://example.com/a") else {
        r.record("unwrapped_b", false)
        return
    }
    r.record("equal", a == b)
}
