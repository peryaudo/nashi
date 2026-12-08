// SPDX-License-Identifier: Apache-2.0
// P4: relativePath against path for an absolute URL.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_p4_absolute(_ r: Recorder) {
    guard let n = NSURL(string: "http://example.com/a%20b/c/") else {
        r.record("unwrapped_n", false)
        return
    }
    r.record("relativePath", n.relativePath)
    r.record("path", n.path)
}
