// SPDX-License-Identifier: Apache-2.0
// P4: relativePath of a relative URL with a base.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_p4_with_base(_ r: Recorder) {
    guard let base = URL(string: "http://example.com/a/b") else {
        r.record("unwrapped_base", false)
        return
    }
    guard let n = NSURL(string: "c%20d/e/", relativeTo: base) else {
        r.record("unwrapped_n", false)
        return
    }
    r.record("relativePath", n.relativePath)
    r.record("path", n.path)
}
