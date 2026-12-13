// SPDX-License-Identifier: Apache-2.0
// N15: nonpositive read lengths on an open file input: the counts, the status and the next ordinary read.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_t_read_nonpositive_file_input(_ r: Recorder) {
    let path = NSTemporaryDirectory() + "nashi_plist_t_read_nonpositive_file_input.bin"
    guard FileManager.default.createFile(atPath: path, contents: Data([1, 2, 3])) else {
        r.record("created", false)
        return
    }
    defer { try? FileManager.default.removeItem(atPath: path) }
    guard let s = InputStream(fileAtPath: path) else {
        r.record("opened_stream", false)
        return
    }
    s.open()
    var buf = [UInt8](repeating: 0xAA, count: 3)
    r.record("first", s.read(&buf, maxLength: 1))
    r.record("zero", s.read(&buf, maxLength: 0))
    r.record("status_zero", s.streamStatus.rawValue)
    r.record("minus_one", s.read(&buf, maxLength: -1))
    r.record("int_min", s.read(&buf, maxLength: Int.min))
    r.record("status_int_min", s.streamStatus.rawValue)
    r.record("next", s.read(&buf, maxLength: 3))
    s.close()
}
