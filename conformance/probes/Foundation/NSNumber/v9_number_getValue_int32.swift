// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_v9_number_getValue_int32(_ r: Recorder) {
    func hex(_ bytes: [UInt8]) -> String {
        bytes.map { $0 < 16 ? "0" + String($0, radix: 16) : String($0, radix: 16) }.joined()
    }
    let n = NSNumber(value: Int32(7))
    let code = String(cString: n.objCType)
    r.record("objCType", code)
    let size = MemoryLayout<Int32>.size
    var buffer = [UInt8](repeating: 0, count: size)
    buffer.withUnsafeMutableBytes { n.getValue($0.baseAddress!, size: size) }
    r.record("bytes", hex(buffer))
}
