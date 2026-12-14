// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_file_NSCharacterSet_missing(_ r: Recorder) {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent("nashi-charset-NSCharacterSet-missing.bitmap")
    try? FileManager.default.removeItem(at: url)
    defer { try? FileManager.default.removeItem(at: url) }
    let set = NSCharacterSet(contentsOfFile: url.path)
    r.record("opened", set != nil)
    r.record("contains", set?.characterIsMember(97))
}
