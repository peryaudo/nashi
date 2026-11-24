// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_dataRepresentation_ascii_is_absolute_true(_ r: Recorder) {
    let u = URL(dataRepresentation: Data("http://example.com/a".utf8), relativeTo: nil, isAbsolute: true)
    r.record("isNil", u == nil)
    r.record("relativeString", u?.relativeString)
    r.record("baseURL", u?.baseURL?.absoluteString)
    r.record("absoluteString", u?.absoluteString)
}
