// SPDX-License-Identifier: Apache-2.0
// Reading with .mappedIfSafe gives the same bytes.
import Foundation
import ProbeKit

func probe_Foundation_Data_file_read_mapped_if_safe(_ r: Recorder) {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent("nashi_probe_Foundation_Data_file_read_mapped_if_safe")
    try? FileManager.default.removeItem(at: url)
    defer { try? FileManager.default.removeItem(at: url) }
    var back: Data? = nil
    do {
        try Data([1, 2, 3]).write(to: url)
        back = try Data(contentsOf: url, options: .mappedIfSafe)
    } catch {}
    r.record("bytes", back.map { Array($0) })
}
