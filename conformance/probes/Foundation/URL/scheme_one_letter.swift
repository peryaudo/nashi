// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_scheme_one_letter(_ r: Recorder) {
    guard let u = URL(string: "x:y") else {
        r.record("parsed", false)
        return
    }
    r.record("value", u.scheme)
}
