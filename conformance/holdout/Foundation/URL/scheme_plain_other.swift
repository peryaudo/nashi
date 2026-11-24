// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_scheme_plain_other(_ r: Recorder) {
    guard let u = URL(string: "ftp://example.org/") else {
        r.record("parsed", false)
        return
    }
    r.record("value", u.scheme)
}
