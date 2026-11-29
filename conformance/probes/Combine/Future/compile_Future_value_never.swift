// SPDX-License-Identifier: Apache-2.0
// Compile probe: Future.value where Failure is Never is read with await alone and gives Output (memo item K2).
import Combine
import ProbeKit

func probe_Combine_Future_compile_Future_value_never(_ r: Recorder) {
    enum TheError: Error {
        case first
        case second
    }
    func read(_ future: Future<Int, Never>) async -> Int {
        let value: Int = await future.value
        return value
    }
    _ = read
    r.record("compiles", true)
}
