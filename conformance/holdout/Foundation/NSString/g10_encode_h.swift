// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_g10_encode_h(_ r: Recorder) {
    let encoded = try? JSONEncoder().encode([NSRange(location: 0, length: 9)])
    r.record("text", encoded.flatMap { String(data: $0, encoding: .utf8) } ?? "<nil>")
}
