// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_data_ascii_strict_receivers(_ r: Recorder) {
    func bytes(_ d: Data?) -> [Int]? { d.map { $0.map { Int($0) } } }
    func generic<S: StringProtocol>(_ s: S, _ lossy: Bool) -> Data? {
        s.data(using: .ascii, allowLossyConversion: lossy)
    }
    let decomposed = "ae\u{301}z"
    let decomposedSlice = ("<" + decomposed + ">").dropFirst().dropLast()
    r.record("decomposedStrictString", bytes(decomposed.data(using: .ascii, allowLossyConversion: false)))
    r.record("decomposedStrictSubstring", bytes(decomposedSlice.data(using: .ascii, allowLossyConversion: false)))
    r.record("decomposedStrictGenericString", bytes(generic(decomposed, false)))
    r.record("decomposedStrictGenericSubstring", bytes(generic(decomposedSlice, false)))
    let supplementary = "a\u{1F600}z"
    let supplementarySlice = ("<" + supplementary + ">").dropFirst().dropLast()
    r.record("supplementaryStrictString", bytes(supplementary.data(using: .ascii, allowLossyConversion: false)))
    r.record("supplementaryStrictSubstring", bytes(supplementarySlice.data(using: .ascii, allowLossyConversion: false)))
    r.record("supplementaryStrictGenericString", bytes(generic(supplementary, false)))
    r.record("supplementaryStrictGenericSubstring", bytes(generic(supplementarySlice, false)))
    let plain = "az"
    let plainSlice = ("<" + plain + ">").dropFirst().dropLast()
    r.record("plainStrictString", bytes(plain.data(using: .ascii, allowLossyConversion: false)))
    r.record("plainStrictSubstring", bytes(plainSlice.data(using: .ascii, allowLossyConversion: false)))
    r.record("plainStrictGenericString", bytes(generic(plain, false)))
    r.record("plainStrictGenericSubstring", bytes(generic(plainSlice, false)))
}
