// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_lastPathComponent_file_invalid_utf8_earlier_component(_ r: Recorder) {
    guard let u = URL(string: "file:///nashi/a%FFb/c.txt") else {
        r.record("parsed", false)
        return
    }
    r.record("value", u.lastPathComponent)
}
