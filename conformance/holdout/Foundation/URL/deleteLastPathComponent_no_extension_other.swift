// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_deleteLastPathComponent_no_extension_other(_ r: Recorder) {
    guard let u = URL(string: "https://example.org/x/y/z") else {
        r.record("parsed", false)
        return
    }
    var v = u
    v.deleteLastPathComponent()
    r.record("absoluteString", v.absoluteString)
}
