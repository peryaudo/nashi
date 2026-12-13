// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_NSURLComponents_members_getters_equal_value(_ r: Recorder) {
    for s in ["https://u:p@h.example:8080/a%20b?q=1&r#f", "mailto:a@b", "//h/p", ""] {
        let o = NSURLComponents(string: s)!
        let v = URLComponents(string: s)!
        r.record("scheme:\(s)", [o.scheme == v.scheme, o.user == v.user, o.password == v.password, o.host == v.host])
        r.record("rest:\(s)", [o.path == v.path, o.percentEncodedPath == v.percentEncodedPath, o.query == v.query, o.fragment == v.fragment, o.port?.intValue == v.port])
        r.record("string:\(s)", o.string)
    }
}
