// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_appending_component_to_relative_with_base_other(_ r: Recorder) {
    guard let base = URL(string: "https://example.org/x/y/") else {
        r.record("base", false)
        return
    }
    guard let u = URL(string: "m", relativeTo: base) else {
        r.record("parsed", false)
        return
    }
    let v = u.appending(component: "n/o")
    r.record("relativeString", v.relativeString)
    r.record("baseURL", v.baseURL?.absoluteString)
    r.record("absoluteString", v.absoluteString)
}
