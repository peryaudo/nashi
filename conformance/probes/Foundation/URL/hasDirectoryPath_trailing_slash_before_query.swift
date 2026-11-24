// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_hasDirectoryPath_trailing_slash_before_query(_ r: Recorder) {
    guard let u = URL(string: "http://example.com/a/?q=b") else {
        r.record("parsed", false)
        return
    }
    r.record("value", u.hasDirectoryPath)
}
