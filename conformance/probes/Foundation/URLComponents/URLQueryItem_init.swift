// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_URLQueryItem_init(_ r: Recorder) {
    let q = URLQueryItem(name: "name", value: "value")
    r.record("name", q.name)
    r.record("value", q.value)
}
