// SPDX-License-Identifier: Apache-2.0
// P4: relativePath of a relative string with an escape and a trailing slash.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_p4_relative_encoded_slash_other(_ r: Recorder) {
    guard let n = NSURL(string: "x%41y/z/") else {
        r.record("unwrapped_n", false)
        return
    }
    r.record("relativePath", n.relativePath)
    r.record("path", n.path)
}
