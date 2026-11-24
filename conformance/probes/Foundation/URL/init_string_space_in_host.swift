// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_string_space_in_host(_ r: Recorder) {
    let u = URL(string: "http://exa mple.com/")
    r.record("isNil", u == nil)
    r.record("absoluteString", u?.absoluteString)
}
