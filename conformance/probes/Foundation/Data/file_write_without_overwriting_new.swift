// SPDX-License-Identifier: Apache-2.0
// Boundary: .withoutOverwriting succeeds when there is no file.
import Foundation
import ProbeKit

func probe_Foundation_Data_file_write_without_overwriting_new(_ r: Recorder) {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent("nashi_probe_Foundation_Data_file_write_without_overwriting_new")
    try? FileManager.default.removeItem(at: url)
    defer { try? FileManager.default.removeItem(at: url) }
    var failed = false
    do {
        try Data([4, 5]).write(to: url, options: .withoutOverwriting)
    } catch {
        failed = true
    }
    r.record("failed", failed)
    r.record("bytes", (try? Data(contentsOf: url)).map { Array($0) })
}
