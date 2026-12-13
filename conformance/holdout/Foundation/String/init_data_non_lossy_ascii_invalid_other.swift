// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_init_data_non_lossy_ascii_invalid_other(_ r: Recorder) {
    func scalars(_ s: String?) -> [String]? {
        s.map { $0.unicodeScalars.map { String($0.value, radix: 16) } }
    }
    let cases: [(String, [UInt8])] = [
        ("unknown", [0x6D, 0x6E, 0x5C, 0x7A]),
        ("shortOctal", [0x5C, 0x32, 0x37, 0x6B]),
        ("shortUnicode", [0x5C, 0x75, 0x34, 0x65, 0x30]),
        ("loneHigh", [0x71, 0x5C, 0x75, 0x64, 0x61, 0x61, 0x61]),
        ("loneLow", [0x5C, 0x75, 0x64, 0x66, 0x66, 0x66, 0x71]),
        ("raw", [0x5A, 0xB5]),
    ]
    for (name, source) in cases {
        r.record(name + "Data", scalars(String(data: Data(source), encoding: .nonLossyASCII)))
        r.record(name + "Bytes", scalars(String(bytes: source, encoding: .nonLossyASCII)))
    }
}
