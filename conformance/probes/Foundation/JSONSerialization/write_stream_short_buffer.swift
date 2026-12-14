// SPDX-License-Identifier: Apache-2.0
// Stream output when the destination has room for only part of the JSON.
import Foundation
import ProbeKit

func probe_Foundation_JSONSerialization_write_stream_short_buffer(_ r: Recorder) {
    var buffer = [UInt8](repeating: 0, count: 3)
    buffer.withUnsafeMutableBufferPointer { storage in
        let stream = OutputStream(toBuffer: storage.baseAddress!, capacity: storage.count)
        stream.open()
        defer { stream.close() }
        var error: NSError?
        let count = JSONSerialization.writeJSONObject([1, 2, 3], to: stream, options: [], error: &error)
        r.record("count", count)
        r.record("errorDomain", error?.domain)
        r.record("errorCode", error?.code)
        r.record("streamErrorDomain", stream.streamError.map { ($0 as NSError).domain })
        r.record("streamErrorCode", stream.streamError.map { ($0 as NSError).code })
    }
    r.record("bytes", buffer)
}
