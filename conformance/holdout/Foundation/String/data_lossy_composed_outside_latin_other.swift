// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_data_lossy_composed_outside_latin_other(_ r: Recorder) {
    func bytes(_ d: Data?) -> [Int]? { d.map { $0.map { Int($0) } } }
    func generic<S: StringProtocol>(_ s: S) -> Data? {
        s.data(using: .windowsCP1252, allowLossyConversion: true)
    }
    let text = "ka\u{308}\u{20D7}\u{303}m"
    let slice = ("<" + text + ">").dropFirst().dropLast()
    r.record("string", bytes(text.data(using: .windowsCP1252, allowLossyConversion: true)))
    r.record("substring", bytes(slice.data(using: .windowsCP1252, allowLossyConversion: true)))
    r.record("genericString", bytes(generic(text)))
    r.record("genericSubstring", bytes(generic(slice)))
}
