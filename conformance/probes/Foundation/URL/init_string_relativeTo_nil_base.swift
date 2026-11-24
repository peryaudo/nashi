// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_string_relativeTo_nil_base(_ r: Recorder) {
    let u = URL(string: "c/d", relativeTo: nil)
    r.record("isNil", u == nil)
    r.record("relativeString", u?.relativeString)
    r.record("hasBase", u?.baseURL != nil)
    r.record("absoluteString", u?.absoluteString)
}
