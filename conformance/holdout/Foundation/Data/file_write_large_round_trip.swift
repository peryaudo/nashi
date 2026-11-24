// SPDX-License-Identifier: Apache-2.0
// 70,000 bytes written and read back.
import Foundation
import ProbeKit

func probe_Foundation_Data_file_write_large_round_trip(_ r: Recorder) {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent("nashi_probe_Foundation_Data_file_write_large_round_trip")
    try? FileManager.default.removeItem(at: url)
    defer { try? FileManager.default.removeItem(at: url) }
    let d = Data((0..<70_000).map { UInt8($0 % 251) })
    var back: Data? = nil
    do {
        try d.write(to: url)
        back = try Data(contentsOf: url)
    } catch {}
    r.record("count", back?.count)
    r.record("equal", back == d)
}
