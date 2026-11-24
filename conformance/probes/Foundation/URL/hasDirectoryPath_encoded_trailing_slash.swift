// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_hasDirectoryPath_encoded_trailing_slash(_ r: Recorder) {
    guard let u = URL(string: "http://example.com/a%2F") else {
        r.record("parsed", false)
        return
    }
    r.record("value", u.hasDirectoryPath)
}
