// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_string_double_slash_only(_ r: Recorder) {
    let u = URL(string: "//")
    r.record("isNil", u == nil)
    r.record("absoluteString", u?.absoluteString)
}
