// SPDX-License-Identifier: Apache-2.0
// Spec memo K14.
import Foundation
import Dispatch
import Combine
import ProbeKit

private final class ObservedTwoSubscribers: NSObject, @unchecked Sendable {
    #if canImport(ObjectiveC)
    @objc dynamic var value: Int = 0
    #else
    dynamic var value: Int = 0
    #endif
}

func probe_Combine_FoundationIntegration_kvo_two_subscribers(_ r: Recorder) {
    let subject = ObservedTwoSubscribers()
    let publisher = subject.publisher(for: \.value)
    var first: [Int] = []
    var second: [Int] = []
    let a = publisher.sink { first.append($0) }
    let b = publisher.sink { second.append($0) }
    subject.value = 1
    subject.value = 2
    r.record("first", first)
    r.record("second", second)
    withExtendedLifetime((a, b)) {}
}
