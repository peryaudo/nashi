// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_queryItems_invalid_utf8_value(_ r: Recorder) {
    guard let c = URLComponents(string: "http://example.com/?a=%FF&b=1") else {
        r.record("parsed", false)
        return
    }
    r.record("queryItems", c.queryItems?.map { [$0.name, $0.value] })
}
