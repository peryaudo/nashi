// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_resolve_base_scheme_only_path(_ r: Recorder) {
    guard let base = URL(string: "mailto:someone@example.com") else {
        r.record("base", false)
        return
    }
    guard let u = URL(string: "x", relativeTo: base) else {
        r.record("parsed", false)
        return
    }
    r.record("absoluteString", u.absoluteString)
}
