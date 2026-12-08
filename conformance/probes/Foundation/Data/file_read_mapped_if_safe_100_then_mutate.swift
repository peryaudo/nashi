// SPDX-License-Identifier: Apache-2.0
// Unspecified (N13): a 100-byte file read with .mappedIfSafe, its first byte written, the file read again.
import Foundation
import ProbeKit

func probe_Foundation_Data_file_read_mapped_if_safe_100_then_mutate(_ r: Recorder) {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent("nashi_probe_Foundation_Data_file_read_mapped_if_safe_100_then_mutate")
    try? FileManager.default.removeItem(at: url)
    defer { try? FileManager.default.removeItem(at: url) }
    var back: Data? = nil
    var again: Data? = nil
    do {
        try Data((0..<100).map { UInt8($0 % 256) }).write(to: url)
        var mapped = try Data(contentsOf: url, options: .mappedIfSafe)
        mapped[0] = 200
        back = mapped
        again = try Data(contentsOf: url)
    } catch {}
    r.record("valueCount", back?.count)
    r.record("valueHead", back.map { Array($0.prefix(3)) })
    r.record("fileCount", again?.count)
    r.record("fileHead", again.map { Array($0.prefix(3)) })
}
