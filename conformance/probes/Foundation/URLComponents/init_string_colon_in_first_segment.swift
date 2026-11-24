// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_init_string_colon_in_first_segment(_ r: Recorder) {
    guard let c = URLComponents(string: "a:b/c") else {
        r.record("parsed", false)
        return
    }
    r.record("scheme", c.scheme)
    r.record("path", c.path)
    r.record("host", c.host)
}
