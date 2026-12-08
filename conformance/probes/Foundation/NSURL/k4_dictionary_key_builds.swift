// SPDX-License-Identifier: Apache-2.0
// K4: NSURL as a Dictionary key builds.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_k4_dictionary_key_builds(_ r: Recorder) {
    guard let a = NSURL(string: "http://example.com/a") else {
        r.record("unwrapped_a", false)
        return
    }
    let d: [NSURL: Int] = [a: 1]
    r.record("value", d[a])
}
