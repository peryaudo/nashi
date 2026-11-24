// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_init_encoding_true_existing_escape(_ r: Recorder) {
    guard let c = URLComponents(string: "http://example.com/a%20b c", encodingInvalidCharacters: true) else {
        r.record("parsed", false)
        return
    }
    r.record("percentEncodedPath", c.percentEncodedPath)
    r.record("path", c.path)
}
