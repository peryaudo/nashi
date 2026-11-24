// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_appendingPathComponent_isDirectory_false_to_absent_file(_ r: Recorder) {
    guard let u = URL(string: "file:///nashi-probe-absent/dir") else {
        r.record("parsed", false)
        return
    }
    let v = u.appendingPathComponent("c", isDirectory: false)
    r.record("absoluteString", v.absoluteString)
}
