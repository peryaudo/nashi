// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_dataRepresentation_ascii_other(_ r: Recorder) {
    let u = URL(dataRepresentation: Data("https://example.org/x?y#z".utf8), relativeTo: nil)
    r.record("isNil", u == nil)
    r.record("relativeString", u?.relativeString)
    r.record("baseURL", u?.baseURL?.absoluteString)
    r.record("absoluteString", u?.absoluteString)
}
