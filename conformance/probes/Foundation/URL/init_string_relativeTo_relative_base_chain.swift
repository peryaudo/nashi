// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_string_relativeTo_relative_base_chain(_ r: Recorder) {
    guard let root = URL(string: "http://example.com/a/b") else {
        r.record("parsed", false)
        return
    }
    guard let middle = URL(string: "c/d", relativeTo: root) else {
        r.record("middle", false)
        return
    }
    guard let u = URL(string: "e", relativeTo: middle) else {
        r.record("parsed", false)
        return
    }
    r.record("relativeString", u.relativeString)
    r.record("baseURL", u.baseURL?.absoluteString)
    r.record("absoluteString", u.absoluteString)
}
