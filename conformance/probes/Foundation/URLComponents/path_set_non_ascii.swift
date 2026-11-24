// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_path_set_non_ascii(_ r: Recorder) {
    guard var c = URLComponents(string: "http://example.com") else {
        r.record("parsed", false)
        return
    }
    c.path = "/\u{E9}/\u{65E5}\u{672C}"
    r.record("path", c.path)
    r.record("percentEncodedPath", c.percentEncodedPath)
}
