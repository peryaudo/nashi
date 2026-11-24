// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_scheme_case_preserved(_ r: Recorder) {
    guard let c = URLComponents(string: "HTTP://example.com/") else {
        r.record("parsed", false)
        return
    }
    r.record("scheme", c.scheme)
    r.record("string", c.string)
}
