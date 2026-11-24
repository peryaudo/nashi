// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_absoluteURL_no_scheme(_ r: Recorder) {
    guard let u = URL(string: "a/b") else {
        r.record("parsed", false)
        return
    }
    r.record("absoluteString", u.absoluteURL.absoluteString)
    r.record("relativeString", u.absoluteURL.relativeString)
    r.record("hasBase", u.absoluteURL.baseURL != nil)
    r.record("equalsSelf", u.absoluteURL == u)
}
