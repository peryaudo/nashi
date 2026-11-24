// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_string_relativeTo_invalid_string(_ r: Recorder) {
    guard let base = URL(string: "http://example.com/a/b") else {
        r.record("parsed", false)
        return
    }
    let u = URL(string: "http://[::1/", relativeTo: base)
    r.record("isNil", u == nil)
}
