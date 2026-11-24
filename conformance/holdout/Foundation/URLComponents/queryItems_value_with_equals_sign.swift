// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_queryItems_value_with_equals_sign(_ r: Recorder) {
    guard let c = URLComponents(string: "http://example.com/?a=b=c") else {
        r.record("parsed", false)
        return
    }
    r.record("queryItems", c.queryItems?.map { [$0.name, $0.value] })
}
