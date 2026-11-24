// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_appendingPathComponent_isDirectory_false_non_ascii_other(_ r: Recorder) {
    guard let u = URL(string: "https://example.org/x") else {
        r.record("parsed", false)
        return
    }
    let v = u.appendingPathComponent("\u{65E5}\u{672C}", isDirectory: false)
    r.record("absoluteString", v.absoluteString)
}
