// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_string_percent_encoded_host(_ r: Recorder) {
    let u = URL(string: "http://ex%61mple.com/")
    r.record("isNil", u == nil)
    r.record("absoluteString", u?.absoluteString)
}
