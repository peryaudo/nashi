// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_appending_queryItems_then_URLComponents_reads_back(_ r: Recorder) {
    guard let u = URL(string: "http://example.com/a/b") else {
        r.record("parsed", false)
        return
    }
    let v = u.appending(queryItems: [URLQueryItem(name: "a b", value: "c&d")])
    let items = URLComponents(url: v, resolvingAgainstBaseURL: true)?.queryItems
    r.record("names", items?.map { $0.name })
    r.record("values", items?.map { $0.value })
}
