// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_scheme_set_with_plus_minus_dot(_ r: Recorder) {
    var c = URLComponents()
    c.scheme = "a1+b-c.d"
    r.record("scheme", c.scheme)
    r.record("string", c.string)
}
