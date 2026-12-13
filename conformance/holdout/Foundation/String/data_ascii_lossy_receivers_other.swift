// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_data_ascii_lossy_receivers_other(_ r: Recorder) {
    let text = "\u{F1}o\u{308}7\u{10348}?"
    let whole = "<" + text + ">"
    let slice = whole.dropFirst().dropLast()
    func bytes(_ d: Data?) -> [Int]? { d.map { $0.map { Int($0) } } }
    func generic<S: StringProtocol>(_ s: S) -> Data? {
        s.data(using: .ascii, allowLossyConversion: true)
    }
    r.record("string", bytes(text.data(using: .ascii, allowLossyConversion: true)))
    r.record("substring", bytes(slice.data(using: .ascii, allowLossyConversion: true)))
    r.record("genericString", bytes(generic(text)))
    r.record("genericSubstring", bytes(generic(slice)))
}
