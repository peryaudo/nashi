// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_dataRepresentation_percent_escapes(_ r: Recorder) {
    let u = URL(dataRepresentation: Data("http://example.com/a%20b".utf8), relativeTo: nil)
    r.record("isNil", u == nil)
    r.record("relativeString", u?.relativeString)
    r.record("baseURL", u?.baseURL?.absoluteString)
    r.record("absoluteString", u?.absoluteString)
}
