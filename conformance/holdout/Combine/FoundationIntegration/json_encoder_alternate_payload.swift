// SPDX-License-Identifier: Apache-2.0
// Spec memo C5.
import Foundation
import Combine
import ProbeKit

func probe_Combine_FoundationIntegration_json_encoder_alternate_payload(_ r: Recorder) {
    struct Point: Codable { let x: Int; let y: Int }
    let point = Point(x: -7, y: 2)
    let coder = JSONEncoder()
    coder.outputFormatting = .sortedKeys
    let direct = try? coder.encode(point)
    var bytes: Data?
    let token = Just(point).encode(encoder: coder).sink(
        receiveCompletion: { _ in },
        receiveValue: { bytes = $0 }
    )
    r.record("matches direct bytes", direct != nil && direct == bytes)
    r.record("text", bytes.map { String(decoding: $0, as: UTF8.self) })
    withExtendedLifetime(token) {}
}
