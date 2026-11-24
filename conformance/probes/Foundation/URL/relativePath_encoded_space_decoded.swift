// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_relativePath_encoded_space_decoded(_ r: Recorder) {
    guard let u = URL(string: "http://example.com/a%20b/c") else {
        r.record("parsed", false)
        return
    }
    r.record("value", u.relativePath)
}
