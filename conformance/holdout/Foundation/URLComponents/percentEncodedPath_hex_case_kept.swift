// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_percentEncodedPath_hex_case_kept(_ r: Recorder) {
    guard var c = URLComponents(string: "http://example.com") else {
        r.record("parsed", false)
        return
    }
    c.percentEncodedPath = "/%e9%E9"
    r.record("percentEncodedPath", c.percentEncodedPath)
    r.record("string", c.string)
}
