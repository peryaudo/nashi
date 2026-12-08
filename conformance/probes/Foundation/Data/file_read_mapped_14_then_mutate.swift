// SPDX-License-Identifier: Apache-2.0
// Bound of N13: a 14-byte file, the inline limit of O1, read with .alwaysMapped and its first byte written.
import Foundation
import ProbeKit

func probe_Foundation_Data_file_read_mapped_14_then_mutate(_ r: Recorder) {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent("nashi_probe_Foundation_Data_file_read_mapped_14_then_mutate")
    try? FileManager.default.removeItem(at: url)
    defer { try? FileManager.default.removeItem(at: url) }
    var value: Data? = nil
    var again: Data? = nil
    do {
        try Data((1...14).map { UInt8($0) }).write(to: url)
        var mapped = try Data(contentsOf: url, options: .alwaysMapped)
        mapped[0] = 200
        value = mapped
        again = try Data(contentsOf: url)
    } catch {}
    r.record("value", value.map { Array($0) })
    r.record("file", again.map { Array($0) })
}
