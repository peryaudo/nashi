// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_deletingLastPathComponent_until_past_root(_ r: Recorder) {
    guard let u = URL(string: "http://example.com/a") else {
        r.record("parsed", false)
        return
    }
    let v = u.deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
    r.record("absoluteString", v.absoluteString)
}
