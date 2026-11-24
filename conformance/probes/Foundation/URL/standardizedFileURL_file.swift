// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_standardizedFileURL_file(_ r: Recorder) {
    guard let u = URL(string: "file:///nashi/a/../b/./c.txt") else {
        r.record("parsed", false)
        return
    }
    let v = u.standardizedFileURL
    r.record("absoluteString", v.absoluteString)
}
