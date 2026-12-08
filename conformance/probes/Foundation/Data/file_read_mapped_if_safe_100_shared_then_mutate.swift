// SPDX-License-Identifier: Apache-2.0
// Bound of N13: a 100-byte file read with .mappedIfSafe and written while a second value shares it.
import Foundation
import ProbeKit

func probe_Foundation_Data_file_read_mapped_if_safe_100_shared_then_mutate(_ r: Recorder) {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent("nashi_probe_Foundation_Data_file_read_mapped_if_safe_100_shared_then_mutate")
    try? FileManager.default.removeItem(at: url)
    defer { try? FileManager.default.removeItem(at: url) }
    var value: Data? = nil
    var other: Data? = nil
    var again: Data? = nil
    do {
        try Data((0..<100).map { UInt8($0) }).write(to: url)
        let mapped = try Data(contentsOf: url, options: .mappedIfSafe)
        var copy = mapped
        withExtendedLifetime(mapped) {
            copy[0] = 200
        }
        value = copy
        other = mapped
        again = try Data(contentsOf: url)
    } catch {}
    r.record("valueHead", value.map { Array($0.prefix(3)) })
    r.record("otherHead", other.map { Array($0.prefix(3)) })
    r.record("fileHead", again.map { Array($0.prefix(3)) })
    r.record("fileCount", again?.count)
}
