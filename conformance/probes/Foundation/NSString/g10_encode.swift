// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_g10_encode(_ r: Recorder) {
    let encoded = try? JSONEncoder().encode([NSRange(location: 3, length: 4)])
    r.record("text", encoded.flatMap { String(data: $0, encoding: .utf8) } ?? "<nil>")
}
