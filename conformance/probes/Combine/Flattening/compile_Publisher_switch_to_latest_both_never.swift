// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.switchToLatest() where neither the receiver nor its output fails returns Publishers.SwitchToLatest of the output and the receiver (iOS 14; which overload is selected is the compiler's, the result type is the same).
import Combine
import ProbeKit

func probe_Combine_Flattening_compile_Publisher_switch_to_latest_both_never(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ upstream: PassthroughSubject<Just<String>, Never>) {
        let publisher: Publishers.SwitchToLatest<Just<String>, PassthroughSubject<Just<String>, Never>> = upstream.switchToLatest()
        _ = publisher
    }
    r.record("compiles", true)
}
