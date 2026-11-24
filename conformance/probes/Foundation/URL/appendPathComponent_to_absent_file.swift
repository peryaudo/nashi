// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_appendPathComponent_to_absent_file(_ r: Recorder) {
    guard let u = URL(string: "file:///nashi-probe-absent/dir") else {
        r.record("parsed", false)
        return
    }
    var v = u
    v.appendPathComponent("c")
    r.record("absoluteString", v.absoluteString)
}
