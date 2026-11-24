// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_deletingPathExtension_relative_single_with_base(_ r: Recorder) {
    guard let base = URL(string: "http://example.com/a/b") else {
        r.record("base", false)
        return
    }
    guard let u = URL(string: "c.txt", relativeTo: base) else {
        r.record("parsed", false)
        return
    }
    let v = u.deletingPathExtension()
    r.record("relativeString", v.relativeString)
    r.record("baseURL", v.baseURL?.absoluteString)
    r.record("absoluteString", v.absoluteString)
}
