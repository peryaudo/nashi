// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.switchToLatest() where the receiver and its output fail alike returns Publishers.SwitchToLatest of the output and the receiver.
import Combine
import ProbeKit

func probe_Combine_Flattening_compile_Publisher_switch_to_latest(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ upstream: PassthroughSubject<PassthroughSubject<String, Oops>, Oops>) {
        let publisher: Publishers.SwitchToLatest<PassthroughSubject<String, Oops>, PassthroughSubject<PassthroughSubject<String, Oops>, Oops>> = upstream.switchToLatest()
        _ = publisher
    }
    func generic<U: Publisher>(_ upstream: U) -> Publishers.SwitchToLatest<U.Output, U> where U.Output: Publisher, U.Failure == U.Output.Failure, U.Failure == Oops { upstream.switchToLatest() }
    r.record("compiles", true)
}
