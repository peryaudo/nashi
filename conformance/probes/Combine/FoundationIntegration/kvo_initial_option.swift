// SPDX-License-Identifier: Apache-2.0
// Spec memo K2.
import Foundation
import Dispatch
import Combine
import ProbeKit

private final class ObservedInitialOption: NSObject, @unchecked Sendable {
    #if canImport(ObjectiveC)
    @objc dynamic var value: Int = 0
    #else
    dynamic var value: Int = 0
    #endif
}

func probe_Combine_FoundationIntegration_kvo_initial_option(_ r: Recorder) {
    let subject = ObservedInitialOption()
    subject.value = 0
    var values: [Int] = []
    let token = subject.publisher(for: \.value, options: [.initial]).sink { values.append($0) }
    for value in [1, 2, 3] { subject.value = value }
    r.record("values", values)
    withExtendedLifetime(token) {}
}
