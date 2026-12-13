// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_init_data_non_lossy_ascii_malformed(_ r: Recorder) {
    func scalars(_ s: String?) -> [String]? {
        s.map { $0.unicodeScalars.map { String($0.value, radix: 16) } }
    }
    let cases: [(String, [UInt8])] = [
        ("trailingBackslash", [0x61, 0x62, 0x5C]),
        ("unknownLetter", [0x61, 0x5C, 0x71, 0x62]),
        ("oneOctal", [0x61, 0x5C, 0x31]),
        ("twoOctal", [0x61, 0x5C, 0x31, 0x32, 0x7A]),
        ("nonOctal", [0x5C, 0x31, 0x38, 0x39]),
        ("octalOverflow", [0x5C, 0x34, 0x30, 0x30]),
        ("shortUnicode", [0x61, 0x5C, 0x75, 0x31, 0x32]),
        ("badHex", [0x5C, 0x75, 0x30, 0x30, 0x67, 0x31, 0x7A]),
        ("capitalU", [0x5C, 0x55, 0x30, 0x30, 0x34, 0x31]),
    ]
    for (name, source) in cases {
        r.record(name + "Data", scalars(String(data: Data(source), encoding: .nonLossyASCII)))
        r.record(name + "Bytes", scalars(String(bytes: source, encoding: .nonLossyASCII)))
    }
}
