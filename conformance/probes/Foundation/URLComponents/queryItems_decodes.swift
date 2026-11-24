// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_queryItems_decodes(_ r: Recorder) {
    guard let c = URLComponents(string: "http://example.com/?n%20ame=v%26%3D&x=a+b") else {
        r.record("parsed", false)
        return
    }
    r.record("queryItems", c.queryItems?.map { [$0.name, $0.value] })
}
