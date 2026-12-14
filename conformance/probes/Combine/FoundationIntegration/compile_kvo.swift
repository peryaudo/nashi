// SPDX-License-Identifier: Apache-2.0
// Spec memo KVOP / KVOpub.
import Foundation
import Combine
import ProbeKit

private final class CompileObserved: NSObject {
    #if canImport(ObjectiveC)
    @objc dynamic var value: Int = 0
    #else
    dynamic var value: Int = 0
    #endif
}

func probe_Combine_FoundationIntegration_compile_kvo(_ r: Recorder) {
    func check(_ subject: CompileObserved) {
        typealias Observation = NSObject.KeyValueObservingPublisher<CompileObserved, Int>
        func types<P: Publisher & Equatable>(_ value: P) where P.Output == Int, P.Failure == Never {}
        let observed: Observation = subject.publisher(for: \.value)
        let direct = Observation(object: subject, keyPath: \.value, options: [])
        let fields: (CompileObserved, KeyPath<CompileObserved, Int>, NSKeyValueObservingOptions) = (direct.object, direct.keyPath, direct.options)
        let changes: Publishers.Map<Observation, Void> = direct.didChange()
        direct.receive(subscriber: Subscribers.Sink<Int, Never>(receiveCompletion: { _ in }, receiveValue: { _ in }))
        types(observed)
        _ = (fields, changes, observed == direct)
    }
    _ = check
    r.record("compiles", true)
}
