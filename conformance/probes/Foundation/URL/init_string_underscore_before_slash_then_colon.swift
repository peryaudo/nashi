// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_string_underscore_before_slash_then_colon(_ r: Recorder) {
    let u = URL(string: "a_b/c:d")
    r.record("isNil", u == nil)
    r.record("absoluteString", u?.absoluteString)
}
