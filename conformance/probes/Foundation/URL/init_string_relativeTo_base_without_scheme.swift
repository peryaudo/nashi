// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_string_relativeTo_base_without_scheme(_ r: Recorder) {
    guard let base = URL(string: "dir/base") else {
        r.record("parsed", false)
        return
    }
    guard let u = URL(string: "leaf", relativeTo: base) else {
        r.record("parsed", false)
        return
    }
    r.record("relativeString", u.relativeString)
    r.record("baseURL", u.baseURL?.absoluteString)
    r.record("absoluteString", u.absoluteString)
}
