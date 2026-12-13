// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_init_data_non_lossy_ascii_escapes_other(_ r: Recorder) {
    func scalars(_ s: String?) -> [String]? {
        s.map { $0.unicodeScalars.map { String($0.value, radix: 16) } }
    }
    let cases: [(String, [UInt8])] = [
        ("mixed", [0x37, 0x5C, 0x31, 0x37, 0x36, 0x5C, 0x75, 0x30, 0x34, 0x31, 0x36, 0x5C, 0x5C, 0x5C, 0x75, 0x64, 0x38, 0x33, 0x34, 0x5C, 0x75, 0x64, 0x64, 0x31, 0x65, 0x5C, 0x30, 0x31, 0x32, 0x3F]),
    ]
    for (name, source) in cases {
        r.record(name + "Data", scalars(String(data: Data(source), encoding: .nonLossyASCII)))
        r.record(name + "Bytes", scalars(String(bytes: source, encoding: .nonLossyASCII)))
    }
}
