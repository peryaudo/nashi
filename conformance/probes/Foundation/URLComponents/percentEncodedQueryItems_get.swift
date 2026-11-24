// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_percentEncodedQueryItems_get(_ r: Recorder) {
    guard let c = URLComponents(string: "http://example.com/?n%20a=v%26&p=q") else {
        r.record("parsed", false)
        return
    }
    r.record("items", c.percentEncodedQueryItems?.map { [$0.name, $0.value] })
}
