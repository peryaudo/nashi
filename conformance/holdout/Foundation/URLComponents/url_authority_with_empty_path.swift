// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_url_authority_with_empty_path(_ r: Recorder) {
    var c = URLComponents()
    c.scheme = "http"
    c.host = "example.com"
    r.record("absoluteString", c.url?.absoluteString)
}
