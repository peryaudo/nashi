// SPDX-License-Identifier: Apache-2.0
// Compile probe: A Deferred whose closure has several statements and a written return type builds without a written generic parameter (memo item K5).
import Combine
import ProbeKit

func probe_Combine_Future_compile_deferred_multi_statement(_ r: Recorder) {
    enum TheError: Error {
        case first
        case second
    }
    let make = { () -> Deferred<Future<Int, Never>> in
        let deferred = Deferred { () -> Future<Int, Never> in
            let base = 3
            return Future { promise in promise(.success(base)) }
        }
        return deferred
    }
    _ = make
    r.record("compiles", true)
}
