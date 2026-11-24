// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_string_relativeTo_nil_base_absolute(_ r: Recorder) {
    let u = URL(string: "https://example.org/z", relativeTo: nil)
    r.record("isNil", u == nil)
    r.record("relativeString", u?.relativeString)
    r.record("hasBase", u?.baseURL != nil)
    r.record("absoluteString", u?.absoluteString)
}
