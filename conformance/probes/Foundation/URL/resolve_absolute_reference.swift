// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_resolve_absolute_reference(_ r: Recorder) {
    guard let base = URL(string: "http://a/b/c/d;p?q") else {
        r.record("base", false)
        return
    }
    guard let u = URL(string: "https://other.example/p?x", relativeTo: base) else {
        r.record("parsed", false)
        return
    }
    r.record("absoluteString", u.absoluteString)
}
