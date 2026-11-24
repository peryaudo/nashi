// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_path_empty_after_authority(_ r: Recorder) {
    guard let c = URLComponents(string: "http://example.com") else {
        r.record("parsed", false)
        return
    }
    r.record("path", c.path)
    r.record("percentEncodedPath", c.percentEncodedPath)
}
