// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_resolvingSymlinksInPath_relative_to_absent_base(_ r: Recorder) {
    guard let base = URL(string: "file:///nashi-probe-absent/a/b") else {
        r.record("base", false)
        return
    }
    guard let u = URL(string: "c/../d", relativeTo: base) else {
        r.record("parsed", false)
        return
    }
    let v = u.resolvingSymlinksInPath()
    r.record("relativeString", v.relativeString)
    r.record("baseURL", v.baseURL?.absoluteString)
    r.record("absoluteString", v.absoluteString)
}
