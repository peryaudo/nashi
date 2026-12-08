// SPDX-License-Identifier: Apache-2.0
// Bound of N13: a 100-byte file read with .mappedIfSafe and only read, one step short of the write.
import Foundation
import ProbeKit

func probe_Foundation_Data_file_read_mapped_if_safe_100_read_only(_ r: Recorder) {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent("nashi_probe_Foundation_Data_file_read_mapped_if_safe_100_read_only")
    try? FileManager.default.removeItem(at: url)
    defer { try? FileManager.default.removeItem(at: url) }
    var value: Data? = nil
    do {
        try Data((0..<100).map { UInt8($0) }).write(to: url)
        value = try Data(contentsOf: url, options: .mappedIfSafe)
    } catch {}
    r.record("count", value?.count)
    r.record("head", value.map { Array($0.prefix(3)) })
    r.record("last", value?.last)
}
