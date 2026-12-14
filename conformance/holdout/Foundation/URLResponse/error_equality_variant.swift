// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_error_equality_variant(_ r: Recorder) {
    let original = URLError(.cannotConnectToHost, userInfo: ["marker": 12])
    let others = [
        URLError(.cannotConnectToHost, userInfo: ["marker": 12]),
        URLError(.cannotConnectToHost, userInfo: ["marker": 13]),
        URLError(.resourceUnavailable, userInfo: ["marker": 12]),
    ]
    for (index, other) in others.enumerated() {
        r.record("case\(index)", [original == other, original.hashValue == other.hashValue])
    }
}
