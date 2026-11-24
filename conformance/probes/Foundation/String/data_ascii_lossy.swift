// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_data_ascii_lossy(_ r: Recorder) {
    func bytes(_ d: Data?) -> [Int]? {
        guard let d else { return nil }
        return d.map { Int($0) }
    }
    r.record("accent", bytes("caf\u{E9}".data(using: .ascii, allowLossyConversion: true)))
    r.record("ideograph", bytes("a\u{4E2D}b".data(using: .ascii, allowLossyConversion: true)))
}
