// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_init_url_file_scheme(_ r: Recorder) {
    guard let u = URL(string: "file:///dir/x%20y") else {
        r.record("url", false)
        return
    }
    guard let c = URLComponents(url: u, resolvingAgainstBaseURL: false) else {
        r.record("parsed", false)
        return
    }
    r.record("scheme", c.scheme)
    r.record("host", c.host)
    r.record("path", c.path)
    r.record("percentEncodedPath", c.percentEncodedPath)
}
