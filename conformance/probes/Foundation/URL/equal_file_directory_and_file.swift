// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_equal_file_directory_and_file(_ r: Recorder) {
    guard let a = URL(string: "file:///nashi/dir/") else {
        r.record("parsed", false)
        return
    }
    guard let b = URL(string: "file:///nashi/dir") else {
        r.record("parsed", false)
        return
    }
    r.record("equal", a == b)
    r.record("notEqual", a != b)
}
