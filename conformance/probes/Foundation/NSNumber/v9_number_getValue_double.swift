// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_v9_number_getValue_double(_ r: Recorder) {
    func hex(_ bytes: [UInt8]) -> String {
        bytes.map { $0 < 16 ? "0" + String($0, radix: 16) : String($0, radix: 16) }.joined()
    }
    let sizes: [String: Int] = ["c": 1, "C": 1, "B": 1, "s": 2, "S": 2, "i": 4, "I": 4, "l": 4, "L": 4, "f": 4, "q": 8, "Q": 8, "d": 8]
    let n = NSNumber(value: Double(2.5))
    let code = String(cString: n.objCType)
    r.record("objCType", code)
    if let size = sizes[code] {
        var buffer = [UInt8](repeating: 0, count: size)
        buffer.withUnsafeMutableBytes { n.getValue($0.baseAddress!, size: size) }
        r.record("bytes", hex(buffer))
    } else {
        r.record("bytes", nil)
    }
}
