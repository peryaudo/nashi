// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_url_path_only(_ r: Recorder) {
    var c = URLComponents()
    c.path = "a/b c"
    r.record("absoluteString", c.url?.absoluteString)
    r.record("relativePath", c.url?.relativePath)
}
