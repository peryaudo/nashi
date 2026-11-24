// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_equal_host_case_other(_ r: Recorder) {
    guard let a = URL(string: "https://Example.Org/") else {
        r.record("parsed", false)
        return
    }
    guard let b = URL(string: "https://example.org/") else {
        r.record("parsed", false)
        return
    }
    r.record("equal", a == b)
    r.record("notEqual", a != b)
}
