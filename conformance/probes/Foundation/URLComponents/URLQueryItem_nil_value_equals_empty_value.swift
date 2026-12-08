// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_URLQueryItem_nil_value_equals_empty_value(_ r: Recorder) {
    let absent = URLQueryItem(name: "k", value: nil)
    let empty = URLQueryItem(name: "k", value: "")
    r.record("equal", absent == empty)
}
