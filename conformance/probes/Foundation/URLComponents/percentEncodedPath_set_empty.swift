// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_percentEncodedPath_set_empty(_ r: Recorder) {
    guard var c = URLComponents(string: "http://example.com/a") else {
        r.record("parsed", false)
        return
    }
    c.percentEncodedPath = ""
    r.record("percentEncodedPath", c.percentEncodedPath)
    r.record("string", c.string)
}
