// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class ChunkRecordingStream: OutputStream {
    private(set) var chunks: [[UInt8]] = []

    override var streamStatus: Stream.Status { .open }
    override var streamError: Error? { nil }
    override var hasSpaceAvailable: Bool { true }

    override func open() {}
    override func close() {}

    override func write(_ buffer: UnsafePointer<UInt8>, maxLength len: Int) -> Int {
        chunks.append(Array(UnsafeBufferPointer(start: buffer, count: len)))
        return len
    }
}

func probe_Foundation_JSONSerialization_write_stream_pretty_chunks(_ r: Recorder) {
    let stream = ChunkRecordingStream(toMemory: ())
    stream.open()
    defer { stream.close() }

    let object: [Any] = [123, "abc"]
    var error: NSError?
    let count = JSONSerialization.writeJSONObject(object, to: stream, options: [.prettyPrinted], error: &error)
    r.record("chunks", stream.chunks)
    r.record("count", count)
    r.record("errorDomain", error?.domain)
    r.record("errorCode", error?.code)
}
