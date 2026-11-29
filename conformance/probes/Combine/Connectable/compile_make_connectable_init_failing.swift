// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether Publishers.MakeConnectable(upstream:) builds over a publisher that can fail, and whether connect() and a subscriber with that failure can then be used on it (memo item K1).
import Combine
import ProbeKit

func probe_Combine_Connectable_compile_make_connectable_init_failing(_ r: Recorder) {
    enum Oops: Error {
        case boom
    }
    func use() {
        let p = Publishers.MakeConnectable(upstream: Fail<Int, Oops>(error: .boom))
        let c: any Cancellable = p.connect()
        let s = p.sink(receiveCompletion: { _ in }, receiveValue: { _ in })
        let typed: Publishers.MakeConnectable<Fail<Int, Oops>> = p
        _ = (c, s, typed)
    }
    _ = use
    r.record("compiles", true)
}
