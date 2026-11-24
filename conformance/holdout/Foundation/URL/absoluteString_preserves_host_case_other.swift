// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_absoluteString_preserves_host_case_other(_ r: Recorder) {
    guard let u = URL(string: "HTTPS://Example.ORG/Path") else {
        r.record("parsed", false)
        return
    }
    r.record("value", u.absoluteString)
}
