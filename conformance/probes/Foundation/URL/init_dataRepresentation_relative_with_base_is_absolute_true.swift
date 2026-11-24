// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_dataRepresentation_relative_with_base_is_absolute_true(_ r: Recorder) {
    guard let base = URL(string: "http://example.com/a/b") else {
        r.record("parsed", false)
        return
    }
    let u = URL(dataRepresentation: Data("c/d".utf8), relativeTo: base, isAbsolute: true)
    r.record("isNil", u == nil)
    r.record("relativeString", u?.relativeString)
    r.record("baseURL", u?.baseURL?.absoluteString)
    r.record("absoluteString", u?.absoluteString)
}
