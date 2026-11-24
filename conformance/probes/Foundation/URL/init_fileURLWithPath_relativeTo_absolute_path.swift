// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_fileURLWithPath_relativeTo_absolute_path(_ r: Recorder) {
    guard let base = URL(string: "file:///nashi-probe-absent/dir/") else {
        r.record("parsed", false)
        return
    }
    let u = URL(fileURLWithPath: "/nashi-probe-absent/x", relativeTo: base)
    r.record("relativeString", u.relativeString)
    r.record("baseURL", u.baseURL?.absoluteString)
    r.record("absoluteString", u.absoluteString)
}
