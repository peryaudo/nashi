// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_data_lossy_composed_then_overline_windows1252(_ r: Recorder) {
    func bytes(_ d: Data?) -> [Int]? { d.map { $0.map { Int($0) } } }
    func generic<S: StringProtocol>(_ s: S) -> Data? {
        s.data(using: .windowsCP1252, allowLossyConversion: true)
    }
    let text = "e\u{301}\u{305}x"
    let slice = ("<" + text + ">").dropFirst().dropLast()
    r.record("string", bytes(text.data(using: .windowsCP1252, allowLossyConversion: true)))
    r.record("substring", bytes(slice.data(using: .windowsCP1252, allowLossyConversion: true)))
    r.record("genericString", bytes(generic(text)))
    r.record("genericSubstring", bytes(generic(slice)))
}
