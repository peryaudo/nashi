// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_URLQueryItem_init_keeps_text_unencoded(_ r: Recorder) {
    let q = URLQueryItem(name: "a%20b&c", value: "d=e \u{E9}")
    r.record("name", q.name)
    r.record("value", q.value)
}
