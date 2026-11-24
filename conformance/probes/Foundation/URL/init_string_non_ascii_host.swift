// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_string_non_ascii_host(_ r: Recorder) {
    let u = URL(string: "http://b\u{FC}cher.example/")
    r.record("isNil", u == nil)
    r.record("absoluteString", u?.absoluteString)
}
