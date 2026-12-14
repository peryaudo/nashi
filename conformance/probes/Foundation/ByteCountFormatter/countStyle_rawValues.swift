// SPDX-License-Identifier: Apache-2.0
// U2: rawValue of each CountStyle case.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_countStyle_rawValues(_ r: Recorder) {
    let cases: [ByteCountFormatter.CountStyle] = [.file, .memory, .decimal, .binary]
    r.record("raw", cases.map { $0.rawValue })
}
