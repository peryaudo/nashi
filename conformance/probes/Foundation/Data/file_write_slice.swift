// SPDX-License-Identifier: Apache-2.0
// Interaction: writing a slice writes only the slice's bytes.
import Foundation
import ProbeKit

func probe_Foundation_Data_file_write_slice(_ r: Recorder) {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent("nashi_probe_Foundation_Data_file_write_slice")
    try? FileManager.default.removeItem(at: url)
    defer { try? FileManager.default.removeItem(at: url) }
    var back: Data? = nil
    do {
        let d = Data([1, 2, 3, 4, 5])
        try d[1..<4].write(to: url)
        back = try Data(contentsOf: url)
    } catch {}
    r.record("bytes", back.map { Array($0) })
}
