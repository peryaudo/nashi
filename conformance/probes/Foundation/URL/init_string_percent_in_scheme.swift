// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_string_percent_in_scheme(_ r: Recorder) {
    let u = URL(string: "ht%74p://example.com/")
    r.record("isNil", u == nil)
    r.record("absoluteString", u?.absoluteString)
}
