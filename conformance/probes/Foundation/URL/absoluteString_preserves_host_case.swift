// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_absoluteString_preserves_host_case(_ r: Recorder) {
    guard let u = URL(string: "http://ExAmPlE.com/") else {
        r.record("parsed", false)
        return
    }
    r.record("value", u.absoluteString)
}
