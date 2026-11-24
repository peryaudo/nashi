// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_standardize_relative_leading_double_dot(_ r: Recorder) {
    guard let u = URL(string: "../a/./b") else {
        r.record("parsed", false)
        return
    }
    var v = u
    v.standardize()
    r.record("absoluteString", v.absoluteString)
}
