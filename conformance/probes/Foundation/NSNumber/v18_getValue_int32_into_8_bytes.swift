// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_v18_getValue_int32_into_8_bytes(_ r: Recorder) {
    func hex(_ bytes: [UInt8]) -> String {
        bytes.map { $0 < 16 ? "0" + String($0, radix: 16) : String($0, radix: 16) }.joined()
    }
    let x: Int32 = 0x01020304
    let v = withUnsafeBytes(of: x) { NSValue(bytes: $0.baseAddress!, objCType: "i") }
    var buffer = [UInt8](repeating: 0xFF, count: 8)
    buffer.withUnsafeMutableBytes { v.getValue($0.baseAddress!) }
    r.record("bytes", hex(buffer))
}
