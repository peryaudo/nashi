// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_appendPathComponent_inner_slash_other(_ r: Recorder) {
    guard let u = URL(string: "https://example.org/x") else {
        r.record("parsed", false)
        return
    }
    var v = u
    v.appendPathComponent("y/z/w")
    r.record("absoluteString", v.absoluteString)
}
