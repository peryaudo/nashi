// SPDX-License-Identifier: Apache-2.0
// Writing below a directory that does not exist; which error.
import Foundation
import ProbeKit

func probe_Foundation_Data_file_write_missing_directory(_ r: Recorder) {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent("nashi_probe_Foundation_Data_file_write_missing_directory")
    try? FileManager.default.removeItem(at: url)
    defer { try? FileManager.default.removeItem(at: url) }
    var domain: String? = nil
    var code: Int? = nil
    do {
        try Data([1]).write(to: url.appendingPathComponent("inner").appendingPathComponent("file"))
    } catch {
        domain = (error as NSError).domain
        code = (error as NSError).code
    }
    r.record("domain", domain)
    r.record("code", code)
}
