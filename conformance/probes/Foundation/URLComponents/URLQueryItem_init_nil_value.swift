// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_URLQueryItem_init_nil_value(_ r: Recorder) {
    let q = URLQueryItem(name: "name", value: nil)
    r.record("name", q.name)
    r.record("valueIsNil", q.value == nil)
}
