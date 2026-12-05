// SPDX-License-Identifier: Apache-2.0
// F3: an array of a Data of three bytes and a Date at reference time 1000, written and read: the bytes and the interval.
import Foundation
import ProbeKit

/// A file of this probe's own in the temporary directory, removed if it is there.
private func tempURL(_ name: String) -> URL {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent(name)
    try? FileManager.default.removeItem(at: url)
    return url
}

func probe_Foundation_NSArray_f3_data_date(_ r: Recorder) {
    let url = tempURL("Foundation_NSArray_f3_data_date.plist")
    defer { try? FileManager.default.removeItem(at: url) }
    let a = NSArray(array: [Data([1, 2, 3]), Date(timeIntervalSinceReferenceDate: 1000)])
    var threw = false
    do { try a.write(to: url) } catch { threw = true }
    r.record("write_threw", threw)
    let back = NSArray(contentsOf: url)
    r.record("bytes", (back?.object(at: 0) as? Data).map { Array($0).map { Int($0) } })
    r.record("interval", (back?.object(at: 1) as? Date)?.timeIntervalSinceReferenceDate)
}
