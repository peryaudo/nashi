// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_file_CharacterSet_empty(_ r: Recorder) {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent("nashi-charset-CharacterSet-empty.bitmap")
    try? FileManager.default.removeItem(at: url)
    defer { try? FileManager.default.removeItem(at: url) }
    let data = Data()
    do {
        try data.write(to: url)
    } catch {
        r.record("fixtureWritten", false)
        return
    }
    let set = CharacterSet(contentsOfFile: url.path)
    r.record("opened", set != nil)
    r.record("contains", set?.contains("a"))
}
