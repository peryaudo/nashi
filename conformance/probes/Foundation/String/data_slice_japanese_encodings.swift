// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_data_slice_japanese_encodings(_ r: Recorder) {
    let whole = "\u{524D}\u{E9}\u{3042}\u{1F600}\u{30A2}\u{5F8C}"
    let a = whole.index(whole.startIndex, offsetBy: 1)
    let b = whole.index(whole.startIndex, offsetBy: 5)
    let slice = whole[a..<b]
    func bytes(_ d: Data?) -> [Int]? { d.map { $0.map { Int($0) } } }
    r.record("eucStrict", bytes(slice.data(using: .japaneseEUC)))
    r.record("eucLossy", bytes(slice.data(using: .japaneseEUC, allowLossyConversion: true)))
    r.record("sjisStrict", bytes(slice.data(using: .shiftJIS)))
    r.record("sjisLossy", bytes(slice.data(using: .shiftJIS, allowLossyConversion: true)))
}
