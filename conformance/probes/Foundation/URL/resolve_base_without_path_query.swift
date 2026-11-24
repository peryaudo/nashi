// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_resolve_base_without_path_query(_ r: Recorder) {
    guard let base = URL(string: "http://example.com") else {
        r.record("base", false)
        return
    }
    guard let u = URL(string: "?q", relativeTo: base) else {
        r.record("parsed", false)
        return
    }
    r.record("absoluteString", u.absoluteString)
}
