// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_appendingPathComponent_isDirectory_true_existing_escape(_ r: Recorder) {
    guard let u = URL(string: "http://example.com/a/b") else {
        r.record("parsed", false)
        return
    }
    let v = u.appendingPathComponent("c%20d", isDirectory: true)
    r.record("absoluteString", v.absoluteString)
}
