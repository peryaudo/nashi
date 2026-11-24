// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_equal_appended_and_parsed(_ r: Recorder) {
    guard let a = URL(string: "http://example.com/a") else {
        r.record("parsed", false)
        return
    }
    guard let b = URL(string: "http://example.com/a/b") else {
        r.record("parsed", false)
        return
    }
    r.record("equal", a.appending(path: "b") == b)
}
