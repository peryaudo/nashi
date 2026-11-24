// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_appendingPathComponent_isDirectory_true_plain_other(_ r: Recorder) {
    guard let u = URL(string: "https://example.org/x") else {
        r.record("parsed", false)
        return
    }
    let v = u.appendingPathComponent("y.txt", isDirectory: true)
    r.record("absoluteString", v.absoluteString)
}
