// SPDX-License-Identifier: Apache-2.0
// T14: an InputStream(fileAtPath:) of a missing path: nil or not, status before and after open, a read, hasBytesAvailable, and whether the error is set.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_t_file_stream_missing_read(_ r: Recorder) {
    guard let s = InputStream(fileAtPath: "/nonexistent-nashi-dir/none.plist") else { r.record("nil", true); return }
    r.record("nil", false)
    r.record("initial", s.streamStatus.rawValue)
    s.open()
    r.record("opened", s.streamStatus.rawValue)
    r.record("error_set", s.streamError != nil)
    var buf = [UInt8](repeating: 0, count: 2)
    r.record("count", s.read(&buf, maxLength: 2))
    r.record("has", s.hasBytesAvailable)
}
