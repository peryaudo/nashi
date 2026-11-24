// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_deletingPathExtension_relative_single_with_base_other(_ r: Recorder) {
    guard let base = URL(string: "https://example.org/x/y/") else {
        r.record("base", false)
        return
    }
    guard let u = URL(string: "m.png", relativeTo: base) else {
        r.record("parsed", false)
        return
    }
    let v = u.deletingPathExtension()
    r.record("relativeString", v.relativeString)
    r.record("baseURL", v.baseURL?.absoluteString)
    r.record("absoluteString", v.absoluteString)
}
