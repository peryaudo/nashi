// SPDX-License-Identifier: Apache-2.0
// Reading with .uncached gives the same bytes.
import Foundation
import ProbeKit

func probe_Foundation_Data_file_read_uncached(_ r: Recorder) {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent("nashi_probe_Foundation_Data_file_read_uncached")
    try? FileManager.default.removeItem(at: url)
    defer { try? FileManager.default.removeItem(at: url) }
    var back: Data? = nil
    do {
        try Data([5, 6, 7, 8]).write(to: url)
        back = try Data(contentsOf: url, options: .uncached)
    } catch {}
    r.record("bytes", back.map { Array($0) })
}
