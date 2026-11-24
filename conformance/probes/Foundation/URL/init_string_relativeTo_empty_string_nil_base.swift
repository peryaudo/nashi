// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_string_relativeTo_empty_string_nil_base(_ r: Recorder) {
    let u = URL(string: "", relativeTo: nil)
    r.record("isNil", u == nil)
}
