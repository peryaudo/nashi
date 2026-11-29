// SPDX-License-Identifier: Apache-2.0
// Compile probe: Deferred has receive(subscriber:) for a subscriber whose Input and Failure are those of the publisher it makes.
import Combine
import ProbeKit

func probe_Combine_Future_compile_Deferred_receive_subscriber(_ r: Recorder) {
    enum TheError: Error {
        case first
        case second
    }
    let attach: (Deferred<Just<Int>>, AnySubscriber<Int, Never>) -> Void = { deferred, subscriber in
        deferred.receive(subscriber: subscriber)
    }
    _ = attach
    r.record("compiles", true)
}
