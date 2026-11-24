// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_string_relative_path_colon_in_later_segment(_ r: Recorder) {
    let u = URL(string: "a/b:c")
    r.record("isNil", u == nil)
    r.record("absoluteString", u?.absoluteString)
}
