// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_dataRepresentation_byte_0xE9_alone(_ r: Recorder) {
    let u = URL(dataRepresentation: Data([104, 116, 116, 112, 58, 47, 47, 97, 47, 233, 98]), relativeTo: nil)
    r.record("isNil", u == nil)
    r.record("relativeString", u?.relativeString)
    r.record("baseURL", u?.baseURL?.absoluteString)
    r.record("absoluteString", u?.absoluteString)
}
