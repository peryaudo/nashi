// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_percentEncodedHost_get(_ r: Recorder) {
    guard let c = URLComponents(string: "http://ex%61mple.com/") else {
        r.record("parsed", false)
        return
    }
    r.record("percentEncodedHost", c.percentEncodedHost)
}
