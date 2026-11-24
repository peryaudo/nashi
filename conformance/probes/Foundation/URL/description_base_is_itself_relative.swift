// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_description_base_is_itself_relative(_ r: Recorder) {
    guard let base = URL(string: "dir/base") else {
        r.record("base", false)
        return
    }
    guard let u = URL(string: "leaf", relativeTo: base) else {
        r.record("parsed", false)
        return
    }
    r.record("description", u.description)
    r.record("describing", String(describing: u))
    r.record("interpolated", "\(u)")
}
