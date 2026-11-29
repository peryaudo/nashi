// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.values of a publisher that cannot fail is a read-only property of type AsyncPublisher<Self>.
import Combine
import ProbeKit

func probe_Combine_AsyncValues_compile_Publisher_values_never(_ r: Recorder) {
    enum TheError: Error {
        case first
        case second
    }
    func read(_ publisher: Just<Int>) -> AsyncPublisher<Just<Int>> {
        return publisher.values
    }
    _ = read
    r.record("compiles", true)
}
