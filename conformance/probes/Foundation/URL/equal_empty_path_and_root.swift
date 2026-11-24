// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_equal_empty_path_and_root(_ r: Recorder) {
    guard let a = URL(string: "http://example.com") else {
        r.record("parsed", false)
        return
    }
    guard let b = URL(string: "http://example.com/") else {
        r.record("parsed", false)
        return
    }
    r.record("equal", a == b)
    r.record("notEqual", a != b)
}
