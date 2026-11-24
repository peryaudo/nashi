// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_appendingPathComponent_isDirectory_documented_example_false(_ r: Recorder) {
    guard let u = URL(string: "http://www.example.com/first/") else {
        r.record("parsed", false)
        return
    }
    let v = u.appendingPathComponent("second", isDirectory: false)
    r.record("absoluteString", v.absoluteString)
}
