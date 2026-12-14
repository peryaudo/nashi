// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_error_equality(_ r: Recorder) {
    let original = URLError(.timedOut, userInfo: ["marker": "one"])
    let others = [
        URLError(.timedOut, userInfo: ["marker": "one"]),
        URLError(.timedOut, userInfo: ["marker": "two"]),
        URLError(.badURL, userInfo: ["marker": "one"]),
    ]
    for (index, other) in others.enumerated() {
        r.record("case\(index)", [original == other, original.hashValue == other.hashValue])
    }
}
