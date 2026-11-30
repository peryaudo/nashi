// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_v6_getValue_size_equal_int64(_ r: Recorder) {
    func hex(_ bytes: [UInt8]) -> String {
        bytes.map { $0 < 16 ? "0" + String($0, radix: 16) : String($0, radix: 16) }.joined()
    }
    let x: Int64 = 0x0102030405060708
    let v = withUnsafeBytes(of: x) { NSValue(bytes: $0.baseAddress!, objCType: "q") }
    r.record("objCType", String(cString: v.objCType))
    var buffer = [UInt8](repeating: 0xFF, count: 16)
    buffer.withUnsafeMutableBytes { v.getValue($0.baseAddress!, size: 8) }
    r.record("bytes", hex(buffer))
}
