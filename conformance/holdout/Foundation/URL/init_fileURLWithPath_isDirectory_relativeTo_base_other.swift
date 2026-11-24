// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_fileURLWithPath_isDirectory_relativeTo_base_other(_ r: Recorder) {
    guard let base = URL(string: "file:///probe/base/") else {
        r.record("parsed", false)
        return
    }
    let u = URL(fileURLWithPath: "leaf.txt", isDirectory: false, relativeTo: base)
    r.record("relativeString", u.relativeString)
    r.record("baseURL", u.baseURL?.absoluteString)
    r.record("absoluteString", u.absoluteString)
}
