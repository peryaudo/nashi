// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_fileURLWithPath_relativeTo_directory_base_other(_ r: Recorder) {
    guard let base = URL(string: "file:///nashi-probe-absent/other/") else {
        r.record("parsed", false)
        return
    }
    let u = URL(fileURLWithPath: "p/q", relativeTo: base)
    r.record("relativeString", u.relativeString)
    r.record("baseURL", u.baseURL?.absoluteString)
    r.record("absoluteString", u.absoluteString)
}
