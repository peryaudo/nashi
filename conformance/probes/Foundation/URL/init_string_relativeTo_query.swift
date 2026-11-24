// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_string_relativeTo_query(_ r: Recorder) {
    guard let base = URL(string: "http://example.com/a/b?old=1") else {
        r.record("base", false)
        return
    }
    guard let u = URL(string: "?q=1", relativeTo: base) else {
        r.record("parsed", false)
        return
    }
    r.record("relativeString", u.relativeString)
    r.record("baseURL", u.baseURL?.absoluteString)
    r.record("absoluteString", u.absoluteString)
}
