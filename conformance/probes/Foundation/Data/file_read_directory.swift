// SPDX-License-Identifier: Apache-2.0
// Boundary: reading a directory; which error.
import Foundation
import ProbeKit

func probe_Foundation_Data_file_read_directory(_ r: Recorder) {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent("nashi_probe_Foundation_Data_file_read_directory")
    try? FileManager.default.removeItem(at: url)
    defer { try? FileManager.default.removeItem(at: url) }
    var domain: String? = nil
    var code: Int? = nil
    do {
        try FileManager.default.createDirectory(at: url, withIntermediateDirectories: false)
        _ = try Data(contentsOf: url)
    } catch {
        domain = (error as NSError).domain
        code = (error as NSError).code
    }
    r.record("domain", domain)
    r.record("code", code)
}
