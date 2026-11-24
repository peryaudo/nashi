// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_URLQueryItem_copy_is_independent(_ r: Recorder) {
    let a = URLQueryItem(name: "n", value: "v")
    var b = a
    b.name = "m"
    b.value = nil
    r.record("name", a.name)
    r.record("value", a.value)
}
