// SPDX-License-Identifier: Apache-2.0
// Spec memo K3.
import Foundation
import Dispatch
import Combine
import ProbeKit

private final class ObservedPriorOption: NSObject, @unchecked Sendable {
    #if canImport(ObjectiveC)
    @objc dynamic var value: Int = 0
    #else
    dynamic var value: Int = 0
    #endif
}

func probe_Combine_FoundationIntegration_kvo_prior_option(_ r: Recorder) {
    let subject = ObservedPriorOption()
    subject.value = 0
    var values: [Int] = []
    let token = subject.publisher(for: \.value, options: [.prior]).sink { values.append($0) }
    for value in [1] { subject.value = value }
    r.record("values", values)
    withExtendedLifetime(token) {}
}
