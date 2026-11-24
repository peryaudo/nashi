// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_compile_percentEncoded_default_arguments(_ r: Recorder) {
    guard let u = URL(string: "http://example.com/") else {
        r.record("parsed", false)
        return
    }
    let values: (String?, String?, String, String?, String?, String?) = (u.fragment(), u.host(), u.path(), u.password(), u.query(), u.user())
    _ = values
    r.record("compiled", true)
}
