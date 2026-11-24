// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_equal_file_localhost_and_empty_host(_ r: Recorder) {
    guard let a = URL(string: "file://localhost/nashi/a") else {
        r.record("parsed", false)
        return
    }
    guard let b = URL(string: "file:///nashi/a") else {
        r.record("parsed", false)
        return
    }
    r.record("equal", a == b)
    r.record("notEqual", a != b)
}
