// SPDX-License-Identifier: Apache-2.0
// Interaction: writing to a value read with .alwaysMapped changes the value and not the file.
import Foundation
import ProbeKit

func probe_Foundation_Data_file_read_mapped_then_mutate(_ r: Recorder) {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent("nashi_probe_Foundation_Data_file_read_mapped_then_mutate")
    try? FileManager.default.removeItem(at: url)
    defer { try? FileManager.default.removeItem(at: url) }
    var back: Data? = nil
    var again: Data? = nil
    do {
        try Data([1, 2, 3]).write(to: url)
        var mapped = try Data(contentsOf: url, options: .alwaysMapped)
        mapped[0] = 9
        back = mapped
        again = try Data(contentsOf: url)
    } catch {}
    r.record("value", back.map { Array($0) })
    r.record("file", again.map { Array($0) })
}
