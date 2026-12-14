// SPDX-License-Identifier: Apache-2.0
// Spec memo K2.
import Foundation
import Dispatch
import Combine
import ProbeKit

private final class ObservedAlternateChanges: NSObject, @unchecked Sendable {
    #if canImport(ObjectiveC)
    @objc dynamic var value: Int = 0
    #else
    dynamic var value: Int = 0
    #endif
}

func probe_Combine_FoundationIntegration_kvo_alternate_changes(_ r: Recorder) {
    let subject = ObservedAlternateChanges()
    subject.value = -5
    var values: [Int] = []
    let token = subject.publisher(for: \.value, options: []).sink { values.append($0) }
    subject.value = 2
    subject.value = -8
    r.record("values", values)
    withExtendedLifetime(token) {}
}
