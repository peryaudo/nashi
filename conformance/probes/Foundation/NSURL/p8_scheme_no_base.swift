// SPDX-License-Identifier: Apache-2.0
// P8: scheme as read back.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_p8_scheme_no_base(_ r: Recorder) {
    guard let n = NSURL(string: "a/b") else {
        r.record("unwrapped_n", false)
        return
    }
    r.record("scheme", n.scheme)
}
