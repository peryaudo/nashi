// SPDX-License-Identifier: Apache-2.0
// Q5: an NSURL Dictionary key looked up by an equal object.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_q5_dictionary_lookup(_ r: Recorder) {
    guard let key = NSURL(string: "http://example.com/a") else {
        r.record("unwrapped_key", false)
        return
    }
    guard let probe = NSURL(string: "http://example.com/a") else {
        r.record("unwrapped_probe", false)
        return
    }
    let d: [NSURL: Int] = [key: 7]
    r.record("value", d[probe])
}
