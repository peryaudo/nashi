// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_URLQueryItem_value_set_nil(_ r: Recorder) {
    var q = URLQueryItem(name: "a", value: "1")
    q.value = nil
    r.record("valueIsNil", q.value == nil)
}
