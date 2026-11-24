// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_baseURL_file(_ r: Recorder) {
    guard let u = URL(string: "file:///nashi/dir/file.txt") else {
        r.record("parsed", false)
        return
    }
    r.record("value", u.baseURL?.absoluteString)
}
