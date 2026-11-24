// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_URLQueryItem_name_set_empty(_ r: Recorder) {
    var q = URLQueryItem(name: "a", value: "1")
    q.name = ""
    r.record("name", q.name)
}
