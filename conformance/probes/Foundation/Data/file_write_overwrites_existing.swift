// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: writing over a longer file, without options.
import Foundation
import ProbeKit

func probe_Foundation_Data_file_write_overwrites_existing(_ r: Recorder) {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent("nashi_probe_Foundation_Data_file_write_overwrites_existing")
    try? FileManager.default.removeItem(at: url)
    defer { try? FileManager.default.removeItem(at: url) }
    var back: Data? = nil
    var failed = false
    do {
        try Data([1, 2, 3, 4, 5]).write(to: url)
        try Data([9]).write(to: url)
        back = try Data(contentsOf: url)
    } catch {
        failed = true
    }
    r.record("failed", failed)
    r.record("bytes", back.map { Array($0) })
}
