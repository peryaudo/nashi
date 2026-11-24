// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_string_scheme_only(_ r: Recorder) {
    var c = URLComponents()
    c.scheme = "x"
    r.record("string", c.string)
}
