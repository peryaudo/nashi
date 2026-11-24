// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_standardized_relative_to_base_climbing(_ r: Recorder) {
    guard let base = URL(string: "http://example.com/a/b/c") else {
        r.record("base", false)
        return
    }
    guard let u = URL(string: "../../d", relativeTo: base) else {
        r.record("parsed", false)
        return
    }
    let v = u.standardized
    r.record("relativeString", v.relativeString)
    r.record("baseURL", v.baseURL?.absoluteString)
    r.record("absoluteString", v.absoluteString)
}
