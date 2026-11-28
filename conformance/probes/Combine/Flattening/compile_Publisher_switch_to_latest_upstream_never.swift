// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.switchToLatest() where the receiver never fails and its output can returns Publishers.SwitchToLatest of the output and SetFailureType over the receiver (iOS 14).
import Combine
import ProbeKit

func probe_Combine_Flattening_compile_Publisher_switch_to_latest_upstream_never(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ upstream: PassthroughSubject<PassthroughSubject<String, Oops>, Never>) {
        let publisher: Publishers.SwitchToLatest<PassthroughSubject<String, Oops>, Publishers.SetFailureType<PassthroughSubject<PassthroughSubject<String, Oops>, Never>, Oops>> = upstream.switchToLatest()
        _ = publisher
    }
    func generic<U: Publisher>(_ upstream: U) -> Publishers.SwitchToLatest<U.Output, Publishers.SetFailureType<U, U.Output.Failure>> where U.Output: Publisher, U.Failure == Never, U.Output.Failure == Oops { upstream.switchToLatest() }
    r.record("compiles", true)
}
