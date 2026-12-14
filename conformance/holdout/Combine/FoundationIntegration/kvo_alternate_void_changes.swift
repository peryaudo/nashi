// SPDX-License-Identifier: Apache-2.0
// Spec memo K7.
import Foundation
import Dispatch
import Combine
import ProbeKit

private final class ObservedDidChange: NSObject, @unchecked Sendable {
    #if canImport(ObjectiveC)
    @objc dynamic var value: Int = 0
    #else
    dynamic var value: Int = 0
    #endif
}

func probe_Combine_FoundationIntegration_kvo_alternate_void_changes(_ r: Recorder) {
    let subject = ObservedDidChange()
    var count = 0
    let token = subject.publisher(for: \.value).didChange().sink { _ in count += 1 }
    subject.value = 7
    subject.value = 15
    subject.value = -3
    r.record("count", count)
    withExtendedLifetime(token) {}
}
