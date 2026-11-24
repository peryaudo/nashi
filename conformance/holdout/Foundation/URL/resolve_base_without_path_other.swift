// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_resolve_base_without_path_other(_ r: Recorder) {
    guard let base = URL(string: "https://example.org") else {
        r.record("base", false)
        return
    }
    guard let u = URL(string: "y/z", relativeTo: base) else {
        r.record("parsed", false)
        return
    }
    r.record("absoluteString", u.absoluteString)
}
