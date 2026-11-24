// SPDX-License-Identifier: Apache-2.0
// write(to:) and init(contentsOf:) give the bytes back.
import Foundation
import ProbeKit

func probe_Foundation_Data_file_write_read_round_trip(_ r: Recorder) {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent("nashi_probe_Foundation_Data_file_write_read_round_trip")
    try? FileManager.default.removeItem(at: url)
    defer { try? FileManager.default.removeItem(at: url) }
    var back: Data? = nil
    var failed = false
    do {
        try Data([1, 2, 3, 250]).write(to: url)
        back = try Data(contentsOf: url)
    } catch {
        failed = true
    }
    r.record("failed", failed)
    r.record("bytes", back.map { Array($0) })
    r.record("startIndex", back?.startIndex)
}
