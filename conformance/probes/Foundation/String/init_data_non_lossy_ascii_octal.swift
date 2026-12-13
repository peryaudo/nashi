// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_init_data_non_lossy_ascii_octal(_ r: Recorder) {
    func scalars(_ s: String?) -> [String]? {
        s.map { $0.unicodeScalars.map { String($0.value, radix: 16) } }
    }
    let cases: [(String, [UInt8])] = [
        ("letter", [0x61, 0x5C, 0x31, 0x30, 0x31, 0x7A]),
        ("latin1", [0x5C, 0x33, 0x35, 0x31, 0x5C, 0x32, 0x30, 0x30, 0x5C, 0x32, 0x34, 0x30]),
        ("zero", [0x61, 0x5C, 0x30, 0x30, 0x30, 0x62]),
        ("highest", [0x5C, 0x33, 0x37, 0x37]),
        ("followedByDigit", [0x5C, 0x31, 0x30, 0x31, 0x32]),
        ("backslash", [0x61, 0x5C, 0x5C, 0x31, 0x30, 0x31]),
    ]
    for (name, source) in cases {
        r.record(name + "Data", scalars(String(data: Data(source), encoding: .nonLossyASCII)))
        r.record(name + "Bytes", scalars(String(bytes: source, encoding: .nonLossyASCII)))
    }
}
