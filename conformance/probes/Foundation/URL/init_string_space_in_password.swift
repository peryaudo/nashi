// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_string_space_in_password(_ r: Recorder) {
    let u = URL(string: "http://user:pa ss@example.com/")
    r.record("isNil", u == nil)
    r.record("absoluteString", u?.absoluteString)
}
