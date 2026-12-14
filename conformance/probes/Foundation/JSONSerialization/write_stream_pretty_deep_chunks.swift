// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class DeepChunkRecordingStream: OutputStream {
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

func probe_Foundation_JSONSerialization_write_stream_pretty_deep_chunks(_ r: Recorder) {
    let stream = DeepChunkRecordingStream(toMemory: ())
    stream.open()
    defer { stream.close() }

    var error: NSError?
    let count = JSONSerialization.writeJSONObject([[[1]]], to: stream, options: [.prettyPrinted], error: &error)
    r.record("chunks", stream.chunks)
    r.record("count", count)
    r.record("errorDomain", error?.domain)
    r.record("errorCode", error?.code)
}
