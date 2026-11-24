// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_init_data_windows_1252(_ r: Recorder) {
    func sco(_ s: String?) -> [String]? {
        guard let s else { return nil }
        return s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    r.record("scalars", sco(String(data: Data([0x80, 0x93, 0xE9]), encoding: .windowsCP1252)))
    r.record("undefinedByte", sco(String(data: Data([0x81]), encoding: .windowsCP1252)))
}
