// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_string_digit_start_colon_opaque_other(_ r: Recorder) {
    let u = URL(string: "9app:y")
    r.record("isNil", u == nil)
    r.record("absoluteString", u?.absoluteString)
}
