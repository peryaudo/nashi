// SPDX-License-Identifier: Apache-2.0
// Buffer stream capacity 46: write of ["a"] as .binary.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_s17_buffer_binary_capacity_46(_ r: Recorder) {
    var buffer = [UInt8](repeating: 0xAA, count: 4096)
    let changed: Int = buffer.withUnsafeMutableBufferPointer { p in
        let s = OutputStream(toBuffer: p.baseAddress!, capacity: 46)
        s.open()
        var err: NSError? = nil
        let n = PropertyListSerialization.writePropertyList(["a"], to: s, format: .binary, options: 0, error: &err)
        r.record("count", n)
        r.record("error_set", err != nil)
        r.record("error_code", err?.code)
        r.record("error_is_write_stream", err?.code == NSPropertyListWriteStreamError)
        r.record("error_domain", err?.domain)
        r.record("status", s.streamStatus.rawValue)
        s.close()
        return p.filter { $0 != 0xAA }.count
    }
    r.record("bytes_changed", changed)
}
