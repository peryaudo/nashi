// SPDX-License-Identifier: Apache-2.0
// A9: whether a member that returns a copy returns the receiver's value.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_a9_standardizingPath_http_other(_ r: Recorder) {
    func absText(_ n: NSURL?) -> String? {
        guard let n else { return nil }
        let s: String? = n.absoluteString
        return s
    }
    guard let n = NSURL(string: "https://example.org/p/../q") else {
        r.record("unwrapped_n", false)
        return
    }
    let result = n.standardizingPath
    r.record("equalToReceiver", result == (n as URL))
    r.record("result_absoluteString", result?.absoluteString)
    r.record("receiver_absoluteString", absText(n))
}
