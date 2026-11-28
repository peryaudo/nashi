// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.switchToLatest() where the output never fails and the receiver can returns Publishers.SwitchToLatest of SetFailureType over the output and Map over the receiver (iOS 14).
import Combine
import ProbeKit

func probe_Combine_Flattening_compile_Publisher_switch_to_latest_inner_never(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ upstream: PassthroughSubject<Just<String>, Oops>) {
        let publisher: Publishers.SwitchToLatest<Publishers.SetFailureType<Just<String>, Oops>, Publishers.Map<PassthroughSubject<Just<String>, Oops>, Publishers.SetFailureType<Just<String>, Oops>>> = upstream.switchToLatest()
        _ = publisher
    }
    func generic<U: Publisher>(_ upstream: U) -> Publishers.SwitchToLatest<Publishers.SetFailureType<U.Output, U.Failure>, Publishers.Map<U, Publishers.SetFailureType<U.Output, U.Failure>>> where U.Output: Publisher, U.Output.Failure == Never, U.Failure == Oops { upstream.switchToLatest() }
    r.record("compiles", true)
}
