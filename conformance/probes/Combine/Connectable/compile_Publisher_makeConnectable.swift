// SPDX-License-Identifier: Apache-2.0
// Compile probe: makeConnectable() exists on a publisher whose failure is Never and returns Publishers.MakeConnectable<Self>.
import Combine
import ProbeKit

func probe_Combine_Connectable_compile_Publisher_makeConnectable(_ r: Recorder) {
    func call<P: Publisher>(_ publisher: P) -> Publishers.MakeConnectable<P> where P.Failure == Never {
        return publisher.makeConnectable()
    }
    let method: (Just<Int>) -> () -> Publishers.MakeConnectable<Just<Int>> = Just<Int>.makeConnectable
    _ = method
    r.record("compiles", true)
}
