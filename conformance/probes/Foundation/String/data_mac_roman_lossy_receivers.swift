// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_data_mac_roman_lossy_receivers(_ r: Recorder) {
    func bytes(_ d: Data?) -> [Int]? { d.map { $0.map { Int($0) } } }
    func generic<S: StringProtocol>(_ s: S, _ lossy: Bool) -> Data? {
        s.data(using: .macOSRoman, allowLossyConversion: lossy)
    }
    let decomposed = "ae\u{301}z"
    let decomposedSlice = ("<" + decomposed + ">").dropFirst().dropLast()
    r.record("decomposedLossyString", bytes(decomposed.data(using: .macOSRoman, allowLossyConversion: true)))
    r.record("decomposedLossySubstring", bytes(decomposedSlice.data(using: .macOSRoman, allowLossyConversion: true)))
    r.record("decomposedLossyGenericString", bytes(generic(decomposed, true)))
    r.record("decomposedLossyGenericSubstring", bytes(generic(decomposedSlice, true)))
    let supplementary = "a\u{1F600}z"
    let supplementarySlice = ("<" + supplementary + ">").dropFirst().dropLast()
    r.record("supplementaryLossyString", bytes(supplementary.data(using: .macOSRoman, allowLossyConversion: true)))
    r.record("supplementaryLossySubstring", bytes(supplementarySlice.data(using: .macOSRoman, allowLossyConversion: true)))
    r.record("supplementaryLossyGenericString", bytes(generic(supplementary, true)))
    r.record("supplementaryLossyGenericSubstring", bytes(generic(supplementarySlice, true)))
}
