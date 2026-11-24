// SPDX-License-Identifier: Apache-2.0
// Reading a missing file with .mappedIfSafe; which error.
import Foundation
import ProbeKit

func probe_Foundation_Data_file_read_missing_mapped(_ r: Recorder) {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent("nashi_probe_Foundation_Data_file_read_missing_mapped")
    try? FileManager.default.removeItem(at: url)
    defer { try? FileManager.default.removeItem(at: url) }
    var domain: String? = nil
    var code: Int? = nil
    do {
        _ = try Data(contentsOf: url, options: .mappedIfSafe)
    } catch {
        domain = (error as NSError).domain
        code = (error as NSError).code
    }
    r.record("domain", domain)
    r.record("code", code)
}
