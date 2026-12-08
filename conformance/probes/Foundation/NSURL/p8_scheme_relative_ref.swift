// SPDX-License-Identifier: Apache-2.0
// P8: scheme of a relative reference with a base.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_p8_scheme_relative_ref(_ r: Recorder) {
    guard let base = URL(string: "http://example.com/a/") else {
        r.record("unwrapped_base", false)
        return
    }
    guard let n = NSURL(string: "c", relativeTo: base) else {
        r.record("unwrapped_n", false)
        return
    }
    r.record("scheme", n.scheme)
}
