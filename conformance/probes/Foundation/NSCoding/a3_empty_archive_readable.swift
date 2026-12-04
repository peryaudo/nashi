// SPDX-License-Identifier: Apache-2.0
// A3: an unarchiver from init(forReadingFrom:) accepts an archive with nothing encoded, and
// containsValue(forKey: "a") of it.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_a3_empty_archive_readable(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    let data = archiver.encodedData
    var threw = false
    var contains: Bool? = nil
    do {
        let unarchiver = try NSKeyedUnarchiver(forReadingFrom: data)
        contains = unarchiver.containsValue(forKey: "a")
        unarchiver.finishDecoding()
    } catch {
        threw = true
    }
    r.record("threw", threw)
    r.record("contains_a", contains)
}
