// SPDX-License-Identifier: Apache-2.0
// Compile probe: assign(to:) exists where the publisher cannot fail, takes a Published.Publisher of its output inout, and returns nothing.
import Combine
import ProbeKit

func probe_Combine_Published_compile_Publisher_assign_to(_ r: Recorder) {
    final class Model {
        @Published var number = 0
    }
    func assign<P: Publisher>(_ upstream: P, _ target: inout Published<P.Output>.Publisher) where P.Failure == Never {
        let result: Void = upstream.assign(to: &target)
        return result
    }
    let property: (Just<Int>, Model) -> Void = { $0.assign(to: &$1.$number) }
    _ = property

    r.record("compiles", true)
}
