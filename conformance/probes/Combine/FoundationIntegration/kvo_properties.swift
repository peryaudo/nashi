// SPDX-License-Identifier: Apache-2.0
// Spec memo K13.
import Foundation
import Dispatch
import Combine
import ProbeKit

private final class ObservedProperties: NSObject, @unchecked Sendable {
    #if canImport(ObjectiveC)
    @objc dynamic var value: Int = 0
    #else
    dynamic var value: Int = 0
    #endif
}

func probe_Combine_FoundationIntegration_kvo_properties(_ r: Recorder) {
    let subject = ObservedProperties()
    let publisher = subject.publisher(for: \.value)
    r.record("default options", publisher.options == [.initial, .new])
    r.record("key path", publisher.keyPath == \ObservedProperties.value)
    r.record("object", publisher.object === subject)
}
