// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_path_property_invalid_utf8_later_component(_ r: Recorder) {
    guard let u = URL(string: "http://example.com/c/a%FFb") else {
        r.record("parsed", false)
        return
    }
    r.record("value", u.path)
}
