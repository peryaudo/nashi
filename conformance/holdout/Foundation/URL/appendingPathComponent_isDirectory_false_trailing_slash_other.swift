// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_appendingPathComponent_isDirectory_false_trailing_slash_other(_ r: Recorder) {
    guard let u = URL(string: "https://example.org/x/y") else {
        r.record("parsed", false)
        return
    }
    let v = u.appendingPathComponent("z/", isDirectory: false)
    r.record("absoluteString", v.absoluteString)
}
