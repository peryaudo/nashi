// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_dataRepresentation_zero_byte(_ r: Recorder) {
    let u = URL(dataRepresentation: Data([97, 0, 98]), relativeTo: nil)
    r.record("isNil", u == nil)
    r.record("relativeString", u?.relativeString)
    r.record("baseURL", u?.baseURL?.absoluteString)
    r.record("absoluteString", u?.absoluteString)
}
