// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_string_plain_other(_ r: Recorder) {
    let u = URL(string: "ftp://files.example.org/pub/readme.txt")
    r.record("isNil", u == nil)
    r.record("absoluteString", u?.absoluteString)
}
