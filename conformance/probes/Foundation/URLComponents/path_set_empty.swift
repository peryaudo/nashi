// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_path_set_empty(_ r: Recorder) {
    guard var c = URLComponents(string: "http://example.com/a/b") else {
        r.record("parsed", false)
        return
    }
    c.path = ""
    r.record("path", c.path)
    r.record("string", c.string)
}
