// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_http_header_collisions(_ r: Recorder) {
    let url = URL(string: "https://example.com/a/b.txt")!
    let samples = [["X-foo": "1", "X-Foo": "2"], ["content-type": "a/b", "Content-Type": "c/d"]]
    for (index, fields) in samples.enumerated() {
        guard let response = HTTPURLResponse(url: url, statusCode: 200, httpVersion: "HTTP/1.1", headerFields: fields) else { r.record("case\(index)", nil); continue }
        let retained = response.allHeaderFields.values.compactMap { $0 as? String }
        let lookups = fields.keys.sorted().map { response.value(forHTTPHeaderField: $0) }
        r.record("case\(index)", [
            "count": response.allHeaderFields.count,
            "bothValuesRetained": Set(retained) == Set(fields.values),
            "retainedValuesAreInputs": retained.allSatisfy { fields.values.contains($0) },
            "lookupsAgree": lookups[0] == lookups[1],
            "lookupsReturnInputValues": lookups.allSatisfy { value in
                value.map { fields.values.contains($0) } ?? false
            },
        ])
    }
}
