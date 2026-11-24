// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_deleteLastPathComponent_encoded_slash(_ r: Recorder) {
    guard let u = URL(string: "http://example.com/a/b%2Fc.txt") else {
        r.record("parsed", false)
        return
    }
    var v = u
    v.deleteLastPathComponent()
    r.record("absoluteString", v.absoluteString)
}
