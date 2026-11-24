// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_resolve_absolute_reference_other(_ r: Recorder) {
    guard let base = URL(string: "https://example.org/x/y/z?bq#bf") else {
        r.record("base", false)
        return
    }
    guard let u = URL(string: "ftp://third.example/q", relativeTo: base) else {
        r.record("parsed", false)
        return
    }
    r.record("absoluteString", u.absoluteString)
}
