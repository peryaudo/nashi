// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether each operator's result can be assigned to its full type, connect() to any Cancellable and to Cancellable without any, and eraseToAnyPublisher() of each publisher has the upstream's output and failure (memo item K2).
import Combine
import ProbeKit

func probe_Combine_Connectable_compile_result_types(_ r: Recorder) {
    enum Oops: Error {
        case boom
    }
    func use(_ upstream: Just<Int>, _ failing: Fail<Int, Oops>) {
        let m: Publishers.MakeConnectable<Just<Int>> = upstream.makeConnectable()
        let c1: Publishers.Multicast<Fail<Int, Oops>, PassthroughSubject<Int, Oops>> = failing.multicast { PassthroughSubject<Int, Oops>() }
        let c2: Publishers.Multicast<Fail<Int, Oops>, PassthroughSubject<Int, Oops>> = failing.multicast(subject: PassthroughSubject<Int, Oops>())
        let s: Publishers.Share<Fail<Int, Oops>> = failing.share()
        let a: Publishers.Autoconnect<Publishers.MakeConnectable<Just<Int>>> = m.autoconnect()
        let k1: any Cancellable = m.connect()
        let k2: Cancellable = c1.connect()
        let k3: any Cancellable = c2.connect()
        let e1: AnyPublisher<Int, Never> = m.eraseToAnyPublisher()
        let e2: AnyPublisher<Int, Oops> = c1.eraseToAnyPublisher()
        let e3: AnyPublisher<Int, Oops> = s.eraseToAnyPublisher()
        let e4: AnyPublisher<Int, Never> = a.eraseToAnyPublisher()
        _ = (k1, k2, k3, e1, e2, e3, e4)
    }
    _ = use
    r.record("compiles", true)
}
