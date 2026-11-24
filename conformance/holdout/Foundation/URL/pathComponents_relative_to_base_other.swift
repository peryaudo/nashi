// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_pathComponents_relative_to_base_other(_ r: Recorder) {
    guard let base = URL(string: "https://example.org/x/y/z") else {
        r.record("base", false)
        return
    }
    guard let u = URL(string: "../e.png", relativeTo: base) else {
        r.record("parsed", false)
        return
    }
    r.record("value", u.pathComponents)
}
