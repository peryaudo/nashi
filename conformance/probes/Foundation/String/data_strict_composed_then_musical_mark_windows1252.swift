// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_data_strict_composed_then_musical_mark_windows1252(_ r: Recorder) {
    func bytes(_ d: Data?) -> [Int]? { d.map { $0.map { Int($0) } } }
    let text = "e\u{301}\u{1D185}\u{302}x"
    let slice = ("<" + text + ">").dropFirst().dropLast()
    r.record("string", bytes(text.data(using: .windowsCP1252, allowLossyConversion: false)))
    r.record("substring", bytes(slice.data(using: .windowsCP1252, allowLossyConversion: false)))
}
