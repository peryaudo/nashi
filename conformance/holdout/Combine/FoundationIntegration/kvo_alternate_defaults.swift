// SPDX-License-Identifier: Apache-2.0
// Spec memo K1.
import Foundation
import Dispatch
import Combine
import ProbeKit

private final class ObservedAlternateDefaults: NSObject, @unchecked Sendable {
    #if canImport(ObjectiveC)
    @objc dynamic var value: Int = 0
    #else
    dynamic var value: Int = 0
    #endif
}

func probe_Combine_FoundationIntegration_kvo_alternate_defaults(_ r: Recorder) {
    let subject = ObservedAlternateDefaults()
    subject.value = 4
    var values: [Int] = []
    let token = subject.publisher(for: \.value).sink { values.append($0) }
    for value in [7, -1, 11] { subject.value = value }
    r.record("values", values)
    withExtendedLifetime(token) {}
}
