// SPDX-License-Identifier: Apache-2.0
// Writing over a longer file with .atomic.
import Foundation
import ProbeKit

func probe_Foundation_Data_file_write_atomic_overwrites(_ r: Recorder) {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent("nashi_probe_Foundation_Data_file_write_atomic_overwrites")
    try? FileManager.default.removeItem(at: url)
    defer { try? FileManager.default.removeItem(at: url) }
    var back: Data? = nil
    var failed = false
    do {
        try Data([1, 2, 3, 4]).write(to: url)
        try Data([7, 8]).write(to: url, options: .atomic)
        back = try Data(contentsOf: url)
    } catch {
        failed = true
    }
    r.record("failed", failed)
    r.record("bytes", back.map { Array($0) })
}
