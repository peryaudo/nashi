// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_path_get_decodes(_ r: Recorder) {
    guard let c = URLComponents(string: "http://example.com/a%20b/c%2Fd") else {
        r.record("parsed", false)
        return
    }
    r.record("path", c.path)
    r.record("percentEncodedPath", c.percentEncodedPath)
}
