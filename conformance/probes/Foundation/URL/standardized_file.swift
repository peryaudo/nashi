// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_standardized_file(_ r: Recorder) {
    guard let u = URL(string: "file:///nashi/a/../b/./c.txt") else {
        r.record("parsed", false)
        return
    }
    let v = u.standardized
    r.record("absoluteString", v.absoluteString)
}
