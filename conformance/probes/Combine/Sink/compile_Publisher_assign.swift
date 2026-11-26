// SPDX-License-Identifier: Apache-2.0
// Compile probe: a Publisher that cannot fail has assign(to:on:), which returns an AnyCancellable.
import Combine
import ProbeKit

func probe_Combine_Sink_compile_Publisher_assign(_ r: Recorder) {
    func attach<P: Publisher, Root>(_ publisher: P, _ keyPath: ReferenceWritableKeyPath<Root, P.Output>, _ object: Root) -> AnyCancellable where P.Failure == Never {
        publisher.assign(to: keyPath, on: object)
    }
    r.record("compiles", true)
}
