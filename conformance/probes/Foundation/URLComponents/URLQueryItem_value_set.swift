// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_URLQueryItem_value_set(_ r: Recorder) {
    var q = URLQueryItem(name: "a", value: nil)
    q.value = "2"
    r.record("value", q.value)
}
