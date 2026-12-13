// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_init_data_boundaries_variant(_ r: Recorder) {
    func sc(_ s: String?) -> [String]? {
        guard let s else { return nil }
        return s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    r.record("asciiHigh", String(data: Data([0x7E, 0x7F, 0xFF]), encoding: .ascii))
    r.record("utf8Truncated", String(data: Data([0x61, 0xE3, 0x81]), encoding: .utf8))
    r.record("utf8BadContinuation", String(data: Data([0xE3, 0x28, 0xA1]), encoding: .utf8))
    r.record("utf16LEPair", sc(String(data: Data([0x3D, 0xD8, 0x80, 0xDE, 0x41, 0x00]), encoding: .utf16LittleEndian)))
    r.record("utf16BOMOnlyBig", sc(String(data: Data([0xFE, 0xFF]), encoding: .utf16)))
    r.record("utf8BOMThenA", sc(String(data: Data([0xEF, 0xBB, 0xBF, 0x41]), encoding: .utf8)))
    r.record("latin1Bytes", sc(String(bytes: [0xC0, 0x20, 0xFF], encoding: .isoLatin1)))
}
