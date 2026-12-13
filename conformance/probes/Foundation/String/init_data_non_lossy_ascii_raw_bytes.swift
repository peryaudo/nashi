// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_init_data_non_lossy_ascii_raw_bytes(_ r: Recorder) {
    func scalars(_ s: String?) -> [String]? {
        s.map { $0.unicodeScalars.map { String($0.value, radix: 16) } }
    }
    let cases: [(String, [UInt8])] = [
        ("controls", [0x00, 0x01, 0x09, 0x0A, 0x0D, 0x1F, 0x7F]),
        ("high", [0x61, 0xE9, 0x62]),
        ("edges", [0x80, 0xFF]),
    ]
    for (name, source) in cases {
        r.record(name + "Data", scalars(String(data: Data(source), encoding: .nonLossyASCII)))
        r.record(name + "Bytes", scalars(String(bytes: source, encoding: .nonLossyASCII)))
    }
}
