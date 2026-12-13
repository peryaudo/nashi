// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_data_non_lossy_ascii_receivers_other(_ r: Recorder) {
    func bytes(_ d: Data?) -> [Int]? { d.map { $0.map { Int($0) } } }
    func generic<S: StringProtocol>(_ s: S, _ lossy: Bool) -> Data? {
        s.data(using: .nonLossyASCII, allowLossyConversion: lossy)
    }
    let mixed = "7n\u{303}\u{10348}?"
    let mixedSlice = ("<" + mixed + ">").dropFirst().dropLast()
    r.record("mixedStrictString", bytes(mixed.data(using: .nonLossyASCII, allowLossyConversion: false)))
    r.record("mixedStrictSubstring", bytes(mixedSlice.data(using: .nonLossyASCII, allowLossyConversion: false)))
    r.record("mixedStrictGenericString", bytes(generic(mixed, false)))
    r.record("mixedStrictGenericSubstring", bytes(generic(mixedSlice, false)))
    r.record("mixedLossyString", bytes(mixed.data(using: .nonLossyASCII, allowLossyConversion: true)))
    r.record("mixedLossySubstring", bytes(mixedSlice.data(using: .nonLossyASCII, allowLossyConversion: true)))
    r.record("mixedLossyGenericString", bytes(generic(mixed, true)))
    r.record("mixedLossyGenericSubstring", bytes(generic(mixedSlice, true)))
}
