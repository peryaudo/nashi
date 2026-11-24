// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_data_ascii_unconvertible(_ r: Recorder) {
    func bytes(_ d: Data?) -> [Int]? {
        guard let d else { return nil }
        return d.map { Int($0) }
    }
    r.record("strict", bytes("caf\u{E9}".data(using: .ascii)))
    r.record("explicitFalse", bytes("caf\u{E9}".data(using: .ascii, allowLossyConversion: false)))
}
