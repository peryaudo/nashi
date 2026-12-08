// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_string_scheme_with_tilde_other(_ r: Recorder) {
    let u = URL(string: "x~y://z")
    r.record("isNil", u == nil)
    r.record("absoluteString", u?.absoluteString)
}
