// SPDX-License-Identifier: Apache-2.0
// Reading with .alwaysMapped gives the same bytes.
import Foundation
import ProbeKit

func probe_Foundation_Data_file_read_always_mapped(_ r: Recorder) {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent("nashi_probe_Foundation_Data_file_read_always_mapped")
    try? FileManager.default.removeItem(at: url)
    defer { try? FileManager.default.removeItem(at: url) }
    var back: Data? = nil
    do {
        try Data([11, 12, 13]).write(to: url)
        back = try Data(contentsOf: url, options: .alwaysMapped)
    } catch {}
    r.record("bytes", back.map { Array($0) })
    r.record("startIndex", back?.startIndex)
}
