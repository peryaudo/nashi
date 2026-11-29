// SPDX-License-Identifier: Apache-2.0
// Compile probe: values, its type inferred, is an AsyncPublisher after map, replaceError(with:) and eraseToAnyPublisher() of publishers that end with a failure of Never, and an AsyncThrowingPublisher after setFailureType(to:) (memo item K9).
import Combine
import ProbeKit

func probe_Combine_AsyncValues_compile_k9_failure_types(_ r: Recorder) {
    enum TheError: Error {
        case first
        case second
    }
    func plain<P: Publisher>(_ sequence: AsyncPublisher<P>) -> Bool {
        return true
    }
    func throwing<P: Publisher>(_ sequence: AsyncThrowingPublisher<P>) -> Bool {
        return true
    }
    let mapped = Just(7).map { $0 }.values
    let failing = Just(7).setFailureType(to: TheError.self).values
    let replaced = PassthroughSubject<Int, TheError>().replaceError(with: 0).values
    let erased = Just(7).eraseToAnyPublisher().values
    r.record("compiles", [plain(mapped), throwing(failing), plain(replaced), plain(erased)])
}
