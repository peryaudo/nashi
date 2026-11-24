// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_appendingPathComponent_empty_other(_ r: Recorder) {
    guard let u = URL(string: "https://example.org/x/y/") else {
        r.record("parsed", false)
        return
    }
    let v = u.appendingPathComponent("")
    r.record("absoluteString", v.absoluteString)
}
