// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_equal_parsed_and_filePath(_ r: Recorder) {
    guard let a = URL(string: "file:///nashi/dir/file.txt") else {
        r.record("parsed", false)
        return
    }
    let b = URL(filePath: "/nashi/dir/file.txt", directoryHint: .notDirectory)
    r.record("equal", a == b)
}
