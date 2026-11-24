// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_description_relative_with_base_other(_ r: Recorder) {
    guard let base = URL(string: "https://example.org/x/y") else {
        r.record("base", false)
        return
    }
    guard let u = URL(string: "?q=1", relativeTo: base) else {
        r.record("parsed", false)
        return
    }
    r.record("description", u.description)
    r.record("describing", String(describing: u))
    r.record("interpolated", "\(u)")
}
