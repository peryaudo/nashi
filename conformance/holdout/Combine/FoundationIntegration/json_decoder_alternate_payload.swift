// SPDX-License-Identifier: Apache-2.0
// Spec memo C5.
import Foundation
import Combine
import ProbeKit

func probe_Combine_FoundationIntegration_json_decoder_alternate_payload(_ r: Recorder) {
    struct Point: Codable { let x: Int; let y: Int }
    let bytes = try? JSONEncoder().encode(Point(x: -7, y: 2))
    var value: Point?
    let token = Just(bytes ?? Data()).decode(type: Point.self, decoder: JSONDecoder()).sink(
        receiveCompletion: { _ in },
        receiveValue: { value = $0 }
    )
    r.record("x", value?.x)
    r.record("y", value?.y)
    withExtendedLifetime(token) {}
}
