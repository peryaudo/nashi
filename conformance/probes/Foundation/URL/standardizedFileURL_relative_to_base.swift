// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_standardizedFileURL_relative_to_base(_ r: Recorder) {
    guard let base = URL(string: "file:///nashi/a/b") else {
        r.record("base", false)
        return
    }
    guard let u = URL(string: "c/../d", relativeTo: base) else {
        r.record("parsed", false)
        return
    }
    let v = u.standardizedFileURL
    r.record("relativeString", v.relativeString)
    r.record("baseURL", v.baseURL?.absoluteString)
    r.record("absoluteString", v.absoluteString)
}
