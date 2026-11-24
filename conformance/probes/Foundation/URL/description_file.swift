// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_description_file(_ r: Recorder) {
    guard let u = URL(string: "file:///nashi/dir/") else {
        r.record("parsed", false)
        return
    }
    r.record("description", u.description)
    r.record("describing", String(describing: u))
    r.record("interpolated", "\(u)")
}
