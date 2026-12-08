// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_pathComponents_invalid_utf8_before_valid_component(_ r: Recorder) {
    guard let u = URL(string: "http://example.com/a%FFb/ok") else {
        r.record("parsed", false)
        return
    }
    r.record("value", u.pathComponents)
}
