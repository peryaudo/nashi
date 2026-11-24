// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_absoluteURL_relative_to_base(_ r: Recorder) {
    guard let base = URL(string: "http://example.com/a/b") else {
        r.record("base", false)
        return
    }
    guard let u = URL(string: "c/d?x#y", relativeTo: base) else {
        r.record("parsed", false)
        return
    }
    r.record("absoluteString", u.absoluteURL.absoluteString)
    r.record("relativeString", u.absoluteURL.relativeString)
    r.record("hasBase", u.absoluteURL.baseURL != nil)
    r.record("equalsSelf", u.absoluteURL == u)
}
