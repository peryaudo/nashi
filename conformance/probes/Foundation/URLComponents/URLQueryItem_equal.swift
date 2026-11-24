// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_URLQueryItem_equal(_ r: Recorder) {
    let a = URLQueryItem(name: "n", value: "v")
    let b = URLQueryItem(name: "n", value: "v")
    r.record("equal", a == b)
    r.record("hashEqual", a.hashValue == b.hashValue)
    r.record("differentName", a == URLQueryItem(name: "m", value: "v"))
    r.record("differentValue", a == URLQueryItem(name: "n", value: "w"))
}
