// SPDX-License-Identifier: Apache-2.0
// B10: standardized bridged to NSURL.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_b10_standardized_bridged(_ r: Recorder) {
    guard let n = NSURL(string: "http://example.com/a/./b/../c") else {
        r.record("unwrapped_n", false)
        return
    }
    let st = n.standardized as NSURL?
    guard let expected = NSURL(string: "http://example.com/a/c") else {
        r.record("unwrapped_expected", false)
        return
    }
    r.record("isNil", st == nil)
    r.record("isEqual", st.map { $0.isEqual(expected) })
}
