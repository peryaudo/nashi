// SPDX-License-Identifier: Apache-2.0
// Compile probe: values of Just(7) assigned to a variable declared as AsyncThrowingPublisher<Just<Int>> (memo item K2).
import Combine
import ProbeKit

func probe_Combine_AsyncValues_compile_k2_values_by_type(_ r: Recorder) {
    enum TheError: Error {
        case first
        case second
    }
    let throwing: AsyncThrowingPublisher<Just<Int>> = Just(7).values
    _ = throwing
    r.record("compiles", true)
}
