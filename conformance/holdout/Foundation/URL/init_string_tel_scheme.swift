// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_string_tel_scheme(_ r: Recorder) {
    let u = URL(string: "tel:+1-555-0100")
    r.record("isNil", u == nil)
    r.record("absoluteString", u?.absoluteString)
}
