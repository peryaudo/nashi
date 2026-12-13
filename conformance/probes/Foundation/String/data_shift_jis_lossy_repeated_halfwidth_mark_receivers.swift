// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_data_shift_jis_lossy_repeated_halfwidth_mark_receivers(_ r: Recorder) {
    func bytes(_ d: Data?) -> [Int]? { d.map { $0.map { Int($0) } } }
    func generic<S: StringProtocol>(_ s: S) -> Data? {
        s.data(using: .shiftJIS, allowLossyConversion: true)
    }
    let inputs: [(String, String)] = [
        ("single", "\u{FF76}\u{3099}a"),
        ("voicedTwice", "\u{FF76}\u{3099}\u{3099}a"),
        ("semivoicedThrice", "\u{FF8A}\u{309A}\u{309A}\u{309A}xy"),
        ("mixed", "\u{FF76}\u{3099}\u{309A}z"),
        ("between", "b\u{FF8A}\u{3099}\u{3099}c"),
    ]
    for (name, input) in inputs {
        let slice = ("<" + input + ">").dropFirst().dropLast()
        r.record(name + " string", bytes(input.data(using: .shiftJIS, allowLossyConversion: true)))
        r.record(name + " substring", bytes(slice.data(using: .shiftJIS, allowLossyConversion: true)))
        r.record(name + " genericString", bytes(generic(input)))
        r.record(name + " genericSubstring", bytes(generic(slice)))
    }
}
