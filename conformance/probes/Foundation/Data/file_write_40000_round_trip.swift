// SPDX-License-Identifier: Apache-2.0
// Normal: 40000 bytes written to a file and read back.
import Foundation
import ProbeKit

func probe_Foundation_Data_file_write_40000_round_trip(_ r: Recorder) {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent("nashi_probe_Foundation_Data_file_write_40000_round_trip")
    try? FileManager.default.removeItem(at: url)
    defer { try? FileManager.default.removeItem(at: url) }
    let d = Data((0..<40_000).map { UInt8($0 % 241) })
    var back: Data? = nil
    do {
        try d.write(to: url)
        back = try Data(contentsOf: url)
    } catch {}
    r.record("count", back?.count)
    r.record("equal", back == d)
}
