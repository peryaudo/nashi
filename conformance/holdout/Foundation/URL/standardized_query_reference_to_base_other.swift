// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_standardized_query_reference_to_base_other(_ r: Recorder) {
    guard let base = URL(string: "https://example.org/x/./y") else {
        r.record("parsed", false)
        return
    }
    guard let u = URL(string: "?k", relativeTo: base) else {
        r.record("parsed", false)
        return
    }
    let v = u.standardized
    r.record("relativeString", v.relativeString)
    r.record("absoluteString", v.absoluteString)
    r.record("baseString", v.baseURL?.absoluteString)
}
