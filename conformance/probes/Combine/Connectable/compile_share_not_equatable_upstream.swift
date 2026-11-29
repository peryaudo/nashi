// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether Publishers.Share over an upstream that is not Equatable supports == and != and can be searched with firstIndex(of:) (memo item K4).
import Combine
import ProbeKit

func probe_Combine_Connectable_compile_share_not_equatable_upstream(_ r: Recorder) {
    func use() {
        let subject = PassthroughSubject<Int, Never>()
        let a = subject.share()
        let b = subject.share()
        let equal = a == b
        let different = a != b
        let index = [a, b].firstIndex(of: b)
        _ = (equal, different, index)
    }
    _ = use
    r.record("compiles", true)
}
