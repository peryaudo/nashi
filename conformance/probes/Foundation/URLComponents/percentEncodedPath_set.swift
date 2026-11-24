// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_percentEncodedPath_set(_ r: Recorder) {
    guard var c = URLComponents(string: "http://example.com") else {
        r.record("parsed", false)
        return
    }
    c.percentEncodedPath = "/a%20b%2Fc"
    r.record("percentEncodedPath", c.percentEncodedPath)
    r.record("path", c.path)
    r.record("string", c.string)
}
