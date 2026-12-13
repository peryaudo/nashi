// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_data_lossy_composed_outside_latin_windows1252(_ r: Recorder) {
    func bytes(_ d: Data?) -> [Int]? { d.map { $0.map { Int($0) } } }
    func generic<S: StringProtocol>(_ s: S) -> Data? {
        s.data(using: .windowsCP1252, allowLossyConversion: true)
    }
    // A composed letter, a mark outside the Latin combining set, a Latin mark.
    let cases: [(String, String)] = [
        ("overline circumflex", "e\u{301}\u{305}\u{302}x"),
        ("sheva circumflex", "e\u{301}\u{5B0}\u{302}x"),
    ]
    for (name, text) in cases {
        let slice = ("<" + text + ">").dropFirst().dropLast()
        r.record("\(name) string", bytes(text.data(using: .windowsCP1252, allowLossyConversion: true)))
        r.record("\(name) substring", bytes(slice.data(using: .windowsCP1252, allowLossyConversion: true)))
        r.record("\(name) genericString", bytes(generic(text)))
        r.record("\(name) genericSubstring", bytes(generic(slice)))
    }
}
