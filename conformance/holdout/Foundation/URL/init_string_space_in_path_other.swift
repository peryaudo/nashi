// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_string_space_in_path_other(_ r: Recorder) {
    let u = URL(string: "https://example.org/one two/three four")
    r.record("isNil", u == nil)
    r.record("absoluteString", u?.absoluteString)
}
