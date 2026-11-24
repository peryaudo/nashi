// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_lastPathComponent_single_relative_component(_ r: Recorder) {
    guard let u = URL(string: "name.ext") else {
        r.record("parsed", false)
        return
    }
    r.record("value", u.lastPathComponent)
}
