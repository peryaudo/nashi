// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_dataRepresentation_absolute_with_base_is_absolute_false(_ r: Recorder) {
    guard let base = URL(string: "http://example.com/a/b") else {
        r.record("parsed", false)
        return
    }
    let u = URL(dataRepresentation: Data("https://other.example/p".utf8), relativeTo: base, isAbsolute: false)
    r.record("isNil", u == nil)
    r.record("relativeString", u?.relativeString)
    r.record("baseURL", u?.baseURL?.absoluteString)
    r.record("absoluteString", u?.absoluteString)
}
