// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_appendPathComponent_isDirectory_true_to_no_scheme(_ r: Recorder) {
    guard let u = URL(string: "a/b") else {
        r.record("parsed", false)
        return
    }
    var v = u
    v.appendPathComponent("c", isDirectory: true)
    r.record("absoluteString", v.absoluteString)
}
