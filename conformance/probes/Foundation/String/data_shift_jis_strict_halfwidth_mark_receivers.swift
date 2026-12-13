// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_data_shift_jis_strict_halfwidth_mark_receivers(_ r: Recorder) {
    func bytes(_ d: Data?) -> [Int]? { d.map { $0.map { Int($0) } } }
    func generic<S: StringProtocol>(_ s: S) -> Data? {
        s.data(using: .shiftJIS, allowLossyConversion: false)
    }
    let inputs: [(String, String)] = [
        ("voiced", "\u{FF76}\u{3099}"),
        ("voicedSupplementary", "\u{FF76}\u{3099}\u{1F600}"),
        ("semivoicedSupplementary", "\u{FF8A}\u{309A}\u{20BB7}"),
    ]
    for (name, input) in inputs {
        let slice = ("<" + input + ">").dropFirst().dropLast()
        r.record(name + " string", bytes(input.data(using: .shiftJIS, allowLossyConversion: false)))
        r.record(name + " substring", bytes(slice.data(using: .shiftJIS, allowLossyConversion: false)))
        r.record(name + " genericString", bytes(generic(input)))
        r.record(name + " genericSubstring", bytes(generic(slice)))
    }
}
