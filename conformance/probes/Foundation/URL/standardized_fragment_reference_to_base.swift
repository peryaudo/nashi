// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_standardized_fragment_reference_to_base(_ r: Recorder) {
    guard let base = URL(string: "http://example.com/a/../b") else {
        r.record("parsed", false)
        return
    }
    guard let u = URL(string: "#f", relativeTo: base) else {
        r.record("parsed", false)
        return
    }
    let v = u.standardized
    r.record("relativeString", v.relativeString)
    r.record("absoluteString", v.absoluteString)
    r.record("baseString", v.baseURL?.absoluteString)
}
