// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_description_absolute_other(_ r: Recorder) {
    guard let u = URL(string: "https://example.org/x") else {
        r.record("parsed", false)
        return
    }
    r.record("description", u.description)
    r.record("describing", String(describing: u))
    r.record("interpolated", "\(u)")
}
