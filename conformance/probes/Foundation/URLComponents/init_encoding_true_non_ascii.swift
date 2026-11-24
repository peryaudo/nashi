// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_init_encoding_true_non_ascii(_ r: Recorder) {
    guard let c = URLComponents(string: "http://b\u{FC}cher.example/pf\u{E4}d?k=\u{FC}", encodingInvalidCharacters: true) else {
        r.record("parsed", false)
        return
    }
    r.record("encodedHost", c.encodedHost)
    r.record("percentEncodedPath", c.percentEncodedPath)
    r.record("percentEncodedQuery", c.percentEncodedQuery)
    r.record("string", c.string)
}
