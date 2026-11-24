// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_scheme_plus_dot_minus(_ r: Recorder) {
    guard let u = URL(string: "a+b.c-d:rest") else {
        r.record("parsed", false)
        return
    }
    r.record("value", u.scheme)
}
