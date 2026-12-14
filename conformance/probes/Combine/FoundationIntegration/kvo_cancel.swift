// SPDX-License-Identifier: Apache-2.0
// Spec memo K8.
import Foundation
import Dispatch
import Combine
import ProbeKit

private final class ObservedCancel: NSObject, @unchecked Sendable {
    #if canImport(ObjectiveC)
    @objc dynamic var value: Int = 0
    #else
    dynamic var value: Int = 0
    #endif
}

func probe_Combine_FoundationIntegration_kvo_cancel(_ r: Recorder) {
    let subject = ObservedCancel()
    var first: [Int] = []
    var second: [Int] = []
    let token = subject.publisher(for: \.value).sink { first.append($0) }
    subject.value = 1
    token.cancel()
    subject.value = 2
    let later = subject.publisher(for: \.value).sink { second.append($0) }
    subject.value = 3
    r.record("cancelled subscriber", first)
    r.record("new subscriber", second)
    withExtendedLifetime(later) {}
}
