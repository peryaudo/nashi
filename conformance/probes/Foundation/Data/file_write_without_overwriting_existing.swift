// SPDX-License-Identifier: Apache-2.0
// .withoutOverwriting fails when the file exists; which error, and what the file holds afterwards.
import Foundation
import ProbeKit

func probe_Foundation_Data_file_write_without_overwriting_existing(_ r: Recorder) {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent("nashi_probe_Foundation_Data_file_write_without_overwriting_existing")
    try? FileManager.default.removeItem(at: url)
    defer { try? FileManager.default.removeItem(at: url) }
    var domain: String? = nil
    var code: Int? = nil
    var back: Data? = nil
    do {
        try Data([1]).write(to: url)
        try Data([2]).write(to: url, options: .withoutOverwriting)
    } catch {
        domain = (error as NSError).domain
        code = (error as NSError).code
    }
    back = try? Data(contentsOf: url)
    r.record("domain", domain)
    r.record("code", code)
    r.record("bytes", back.map { Array($0) })
}
