// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_description_absolute_string_with_base(_ r: Recorder) {
    guard let base = URL(string: "http://example.com/a/b") else {
        r.record("base", false)
        return
    }
    guard let u = URL(string: "https://other.example/p", relativeTo: base) else {
        r.record("parsed", false)
        return
    }
    r.record("description", u.description)
    r.record("describing", String(describing: u))
    r.record("interpolated", "\(u)")
}
