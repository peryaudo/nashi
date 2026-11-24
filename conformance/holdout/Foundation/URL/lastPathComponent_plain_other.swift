// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_lastPathComponent_plain_other(_ r: Recorder) {
    guard let u = URL(string: "https://example.org/x/y/z.tar.gz") else {
        r.record("parsed", false)
        return
    }
    r.record("value", u.lastPathComponent)
}
