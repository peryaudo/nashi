// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_string_preserves_parsed_encoding(_ r: Recorder) {
    guard let c = URLComponents(string: "http://example.com/%7Euser/%e9?x=%41") else {
        r.record("parsed", false)
        return
    }
    r.record("string", c.string)
}
