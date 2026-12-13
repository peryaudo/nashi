// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_data_shift_jis_lossy_standalone_fullwidth_mark_receivers(_ r: Recorder) {
    func bytes(_ d: Data?) -> [Int]? { d.map { $0.map { Int($0) } } }
    func generic<S: StringProtocol>(_ s: S) -> Data? {
        s.data(using: .shiftJIS, allowLossyConversion: true)
    }
    let inputs: [(String, String)] = [
        ("standaloneOnce", "\u{3099}"),
        ("standaloneRun", "a\u{3099}\u{309A}\u{3099}b"),
        ("fullwidthAOnce", "\u{30A2}\u{3099}a"),
        ("fullwidthARun", "\u{30A2}\u{3099}\u{3099}\u{3099}a"),
        ("fullwidthKaRun", "\u{30AB}\u{309A}\u{309A}z"),
    ]
    for (name, input) in inputs {
        let slice = ("<" + input + ">").dropFirst().dropLast()
        r.record(name + " string", bytes(input.data(using: .shiftJIS, allowLossyConversion: true)))
        r.record(name + " substring", bytes(slice.data(using: .shiftJIS, allowLossyConversion: true)))
        r.record(name + " genericString", bytes(generic(input)))
        r.record(name + " genericSubstring", bytes(generic(slice)))
    }
}
