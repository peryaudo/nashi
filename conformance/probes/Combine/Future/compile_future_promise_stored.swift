// SPDX-License-Identifier: Apache-2.0
// Compile probe: The promise can be stored from inside the closure in a variable of the type Future.Promise and of the plain function type, and called later (memo item K1).
import Combine
import ProbeKit

func probe_Combine_Future_compile_future_promise_stored(_ r: Recorder) {
    enum TheError: Error {
        case first
        case second
    }
    final class Holder {
        var promise: Future<Int, Never>.Promise?
        var plain: ((Result<Int, Never>) -> Void)?
    }
    let make = { () -> Future<Int, Never> in
        let holder = Holder()
        let future = Future<Int, Never> { promise in
            holder.promise = promise
            holder.plain = promise
        }
        holder.promise?(.success(1))
        holder.plain?(.success(2))
        return future
    }
    _ = make
    r.record("compiles", true)
}
