// SPDX-License-Identifier: Apache-2.0
// Spec memo K3.
import Foundation
import Dispatch
import Combine
import ProbeKit

private final class ObservedAlternatePrior: NSObject, @unchecked Sendable {
    #if canImport(ObjectiveC)
    @objc dynamic var value: Int = 0
    #else
    dynamic var value: Int = 0
    #endif
}

func probe_Combine_FoundationIntegration_kvo_alternate_prior(_ r: Recorder) {
    let subject = ObservedAlternatePrior()
    subject.value = 8
    var values: [Int] = []
    let token = subject.publisher(for: \.value, options: [.prior]).sink { values.append($0) }
    for value in [-3] { subject.value = value }
    r.record("values", values)
    withExtendedLifetime(token) {}
}
