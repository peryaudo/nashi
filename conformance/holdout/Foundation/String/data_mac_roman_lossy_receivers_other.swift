// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_data_mac_roman_lossy_receivers_other(_ r: Recorder) {
    func bytes(_ d: Data?) -> [Int]? { d.map { $0.map { Int($0) } } }
    func generic<S: StringProtocol>(_ s: S, _ lossy: Bool) -> Data? {
        s.data(using: .macOSRoman, allowLossyConversion: lossy)
    }
    let mixed = "o\u{308}5\u{1D11E}!"
    let mixedSlice = ("<" + mixed + ">").dropFirst().dropLast()
    r.record("mixedLossyString", bytes(mixed.data(using: .macOSRoman, allowLossyConversion: true)))
    r.record("mixedLossySubstring", bytes(mixedSlice.data(using: .macOSRoman, allowLossyConversion: true)))
    r.record("mixedLossyGenericString", bytes(generic(mixed, true)))
    r.record("mixedLossyGenericSubstring", bytes(generic(mixedSlice, true)))
}
