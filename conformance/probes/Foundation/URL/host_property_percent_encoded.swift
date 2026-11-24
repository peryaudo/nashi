// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_host_property_percent_encoded(_ r: Recorder) {
    guard let u = URL(string: "http://ex%61mple.com/") else {
        r.record("parsed", false)
        return
    }
    r.record("value", u.host)
}
