// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_debug_description_path_only(_ r: Recorder) {
    guard let c = URLComponents(string: "mailto:someone@example.com") else {
        r.record("parsed", false)
        return
    }
    r.record("debugDescription", c.debugDescription)
}
