// SPDX-License-Identifier: Apache-2.0
// Writing over a shorter file with .atomic replaces it.
import Foundation
import ProbeKit

func probe_Foundation_Data_file_write_atomic_over_existing(_ r: Recorder) {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent("nashi_probe_Foundation_Data_file_write_atomic_over_existing")
    try? FileManager.default.removeItem(at: url)
    defer { try? FileManager.default.removeItem(at: url) }
    var back: Data? = nil
    var failed = false
    do {
        try Data([1]).write(to: url)
        try Data([4, 5, 6]).write(to: url, options: .atomic)
        back = try Data(contentsOf: url)
    } catch {
        failed = true
    }
    r.record("failed", failed)
    r.record("bytes", back.map { Array($0) })
}
