// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_deletingLastPathComponent_extension_with_space(_ r: Recorder) {
    guard let u = URL(string: "http://example.com/a/b.t%20xt") else {
        r.record("parsed", false)
        return
    }
    let v = u.deletingLastPathComponent()
    r.record("absoluteString", v.absoluteString)
}
