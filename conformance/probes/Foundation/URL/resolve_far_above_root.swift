// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_resolve_far_above_root(_ r: Recorder) {
    guard let base = URL(string: "http://a/b/c/d;p?q") else {
        r.record("base", false)
        return
    }
    guard let u = URL(string: "../../../../g", relativeTo: base) else {
        r.record("parsed", false)
        return
    }
    r.record("absoluteString", u.absoluteString)
}
