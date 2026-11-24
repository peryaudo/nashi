// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_standardized_double_slashes(_ r: Recorder) {
    guard let u = URL(string: "http://example.com/a//b/../c") else {
        r.record("parsed", false)
        return
    }
    let v = u.standardized
    r.record("absoluteString", v.absoluteString)
}
