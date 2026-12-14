// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_h_file_NSMutableCharacterSet_another_extension(_ r: Recorder) {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent("nashi-charset-NSMutableCharacterSet-another_extension.bin")
    try? FileManager.default.removeItem(at: url)
    defer { try? FileManager.default.removeItem(at: url) }
    var data = Data(repeating: 0, count: 8192)
    data[12] = 2
    do {
        try data.write(to: url)
    } catch {
        r.record("fixtureWritten", false)
        return
    }
    let set = NSMutableCharacterSet(contentsOfFile: url.path)
    r.record("opened", set != nil)
    r.record("contains", set?.characterIsMember(97))
}
