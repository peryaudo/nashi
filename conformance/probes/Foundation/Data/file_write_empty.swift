// SPDX-License-Identifier: Apache-2.0
// Boundary: an empty Data writes a file that reads back empty.
import Foundation
import ProbeKit

func probe_Foundation_Data_file_write_empty(_ r: Recorder) {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent("nashi_probe_Foundation_Data_file_write_empty")
    try? FileManager.default.removeItem(at: url)
    defer { try? FileManager.default.removeItem(at: url) }
    var count: Int? = nil
    var failed = false
    do {
        try Data().write(to: url)
        count = try Data(contentsOf: url).count
    } catch {
        failed = true
    }
    r.record("failed", failed)
    r.record("exists", FileManager.default.fileExists(atPath: url.path))
    r.record("count", count)
}
