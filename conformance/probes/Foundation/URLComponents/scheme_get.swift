// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_scheme_get(_ r: Recorder) {
    guard let c = URLComponents(string: "https://example.com/") else {
        r.record("parsed", false)
        return
    }
    r.record("scheme", c.scheme)
}
