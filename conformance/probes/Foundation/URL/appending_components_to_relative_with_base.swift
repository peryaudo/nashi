// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_appending_components_to_relative_with_base(_ r: Recorder) {
    guard let base = URL(string: "http://example.com/a/b") else {
        r.record("base", false)
        return
    }
    guard let u = URL(string: "c", relativeTo: base) else {
        r.record("parsed", false)
        return
    }
    let v = u.appending(components: "d", "e")
    r.record("relativeString", v.relativeString)
    r.record("baseURL", v.baseURL?.absoluteString)
    r.record("absoluteString", v.absoluteString)
}
