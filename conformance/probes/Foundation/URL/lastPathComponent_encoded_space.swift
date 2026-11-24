// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_lastPathComponent_encoded_space(_ r: Recorder) {
    guard let u = URL(string: "http://example.com/a/my%20file.txt") else {
        r.record("parsed", false)
        return
    }
    r.record("value", u.lastPathComponent)
}
