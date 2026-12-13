// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_data_non_lossy_ascii_receivers(_ r: Recorder) {
    func bytes(_ d: Data?) -> [Int]? { d.map { $0.map { Int($0) } } }
    func generic<S: StringProtocol>(_ s: S, _ lossy: Bool) -> Data? {
        s.data(using: .nonLossyASCII, allowLossyConversion: lossy)
    }
    let decomposed = "ae\u{301}z"
    let decomposedSlice = ("<" + decomposed + ">").dropFirst().dropLast()
    r.record("decomposedStrictString", bytes(decomposed.data(using: .nonLossyASCII, allowLossyConversion: false)))
    r.record("decomposedStrictSubstring", bytes(decomposedSlice.data(using: .nonLossyASCII, allowLossyConversion: false)))
    r.record("decomposedStrictGenericString", bytes(generic(decomposed, false)))
    r.record("decomposedStrictGenericSubstring", bytes(generic(decomposedSlice, false)))
    r.record("decomposedLossyString", bytes(decomposed.data(using: .nonLossyASCII, allowLossyConversion: true)))
    r.record("decomposedLossySubstring", bytes(decomposedSlice.data(using: .nonLossyASCII, allowLossyConversion: true)))
    r.record("decomposedLossyGenericString", bytes(generic(decomposed, true)))
    r.record("decomposedLossyGenericSubstring", bytes(generic(decomposedSlice, true)))
    let supplementary = "a\u{1F600}z"
    let supplementarySlice = ("<" + supplementary + ">").dropFirst().dropLast()
    r.record("supplementaryStrictString", bytes(supplementary.data(using: .nonLossyASCII, allowLossyConversion: false)))
    r.record("supplementaryStrictSubstring", bytes(supplementarySlice.data(using: .nonLossyASCII, allowLossyConversion: false)))
    r.record("supplementaryStrictGenericString", bytes(generic(supplementary, false)))
    r.record("supplementaryStrictGenericSubstring", bytes(generic(supplementarySlice, false)))
    r.record("supplementaryLossyString", bytes(supplementary.data(using: .nonLossyASCII, allowLossyConversion: true)))
    r.record("supplementaryLossySubstring", bytes(supplementarySlice.data(using: .nonLossyASCII, allowLossyConversion: true)))
    r.record("supplementaryLossyGenericString", bytes(generic(supplementary, true)))
    r.record("supplementaryLossyGenericSubstring", bytes(generic(supplementarySlice, true)))
}
