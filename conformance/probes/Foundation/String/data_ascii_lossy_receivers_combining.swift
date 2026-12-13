// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_data_ascii_lossy_receivers_combining(_ r: Recorder) {
    func bytes(_ d: Data?) -> [Int]? { d.map { $0.map { Int($0) } } }
    func generic<S: StringProtocol>(_ s: S, _ lossy: Bool) -> Data? {
        s.data(using: .ascii, allowLossyConversion: lossy)
    }
    let unrelated = "q\u{301}x\u{308}z"
    let unrelatedSlice = ("<" + unrelated + ">").dropFirst().dropLast()
    r.record("unrelatedLossyString", bytes(unrelated.data(using: .ascii, allowLossyConversion: true)))
    r.record("unrelatedLossySubstring", bytes(unrelatedSlice.data(using: .ascii, allowLossyConversion: true)))
    r.record("unrelatedLossyGenericString", bytes(generic(unrelated, true)))
    r.record("unrelatedLossyGenericSubstring", bytes(generic(unrelatedSlice, true)))
    let stacked = "e\u{323}\u{301}z"
    let stackedSlice = ("<" + stacked + ">").dropFirst().dropLast()
    r.record("stackedLossyString", bytes(stacked.data(using: .ascii, allowLossyConversion: true)))
    r.record("stackedLossySubstring", bytes(stackedSlice.data(using: .ascii, allowLossyConversion: true)))
    r.record("stackedLossyGenericString", bytes(generic(stacked, true)))
    r.record("stackedLossyGenericSubstring", bytes(generic(stackedSlice, true)))
    let musical = "a\u{1D165}z"
    let musicalSlice = ("<" + musical + ">").dropFirst().dropLast()
    r.record("musicalLossyString", bytes(musical.data(using: .ascii, allowLossyConversion: true)))
    r.record("musicalLossySubstring", bytes(musicalSlice.data(using: .ascii, allowLossyConversion: true)))
    r.record("musicalLossyGenericString", bytes(generic(musical, true)))
    r.record("musicalLossyGenericSubstring", bytes(generic(musicalSlice, true)))
}
