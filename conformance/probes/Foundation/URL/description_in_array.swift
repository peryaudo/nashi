// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_description_in_array(_ r: Recorder) {
    guard let u = URL(string: "http://example.com/a") else {
        r.record("parsed", false)
        return
    }
    r.record("text", String(describing: [u]))
}
