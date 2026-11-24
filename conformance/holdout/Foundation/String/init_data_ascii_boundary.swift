// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_init_data_ascii_boundary(_ r: Recorder) {
    func sco(_ s: String?) -> [String]? {
        guard let s else { return nil }
        return s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    r.record("highestAscii", sco(String(data: Data([0x00, 0x7F]), encoding: .ascii)))
    r.record("firstNonAscii", String(data: Data([0x80]), encoding: .ascii))
}
