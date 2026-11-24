// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_queryItems_empty_for_empty_query(_ r: Recorder) {
    guard let c = URLComponents(string: "http://example.com/?") else {
        r.record("parsed", false)
        return
    }
    r.record("queryItemsIsNil", c.queryItems == nil)
    r.record("count", c.queryItems?.count)
}
