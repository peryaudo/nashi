// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_v18_getValue_int16_into_8_bytes(_ r: Recorder) {
    func hex(_ bytes: [UInt8]) -> String {
        bytes.map { $0 < 16 ? "0" + String($0, radix: 16) : String($0, radix: 16) }.joined()
    }
    let x: Int16 = 0x0102
    let v = withUnsafeBytes(of: x) { NSValue(bytes: $0.baseAddress!, objCType: "s") }
    var buffer = [UInt8](repeating: 0xFF, count: 8)
    buffer.withUnsafeMutableBytes { v.getValue($0.baseAddress!) }
    r.record("bytes", hex(buffer))
}
