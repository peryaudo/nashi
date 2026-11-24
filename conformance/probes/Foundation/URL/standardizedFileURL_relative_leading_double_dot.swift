// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_standardizedFileURL_relative_leading_double_dot(_ r: Recorder) {
    guard let u = URL(string: "../a/./b") else {
        r.record("parsed", false)
        return
    }
    let v = u.standardizedFileURL
    r.record("absoluteString", v.absoluteString)
}
