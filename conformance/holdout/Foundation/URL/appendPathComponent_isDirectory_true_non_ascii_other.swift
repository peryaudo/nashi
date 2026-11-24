// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_appendPathComponent_isDirectory_true_non_ascii_other(_ r: Recorder) {
    guard let u = URL(string: "https://example.org/x") else {
        r.record("parsed", false)
        return
    }
    var v = u
    v.appendPathComponent("\u{65E5}\u{672C}", isDirectory: true)
    r.record("absoluteString", v.absoluteString)
}
