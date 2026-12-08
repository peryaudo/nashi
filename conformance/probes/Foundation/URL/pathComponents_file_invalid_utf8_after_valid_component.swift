// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_pathComponents_file_invalid_utf8_after_valid_component(_ r: Recorder) {
    guard let u = URL(string: "file:///nashi/ok/a%FFb") else {
        r.record("parsed", false)
        return
    }
    r.record("value", u.pathComponents)
}
