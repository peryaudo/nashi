// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class ChunkRetryStream: OutputStream {
    private var zerosBeforeFirstWrite = 0
    private var zerosBeforeSecondWrite = 0
    private(set) var acceptedChunks: [[UInt8]] = []
    private(set) var writeResults: [Int] = []

    override var streamStatus: Stream.Status { .open }
    override var streamError: Error? { nil }
    override var hasSpaceAvailable: Bool { true }

    override func open() {}
    override func close() {}

    override func write(_ buffer: UnsafePointer<UInt8>, maxLength len: Int) -> Int {
        switch acceptedChunks.count {
        case 0 where zerosBeforeFirstWrite < 10:
            zerosBeforeFirstWrite += 1
        case 1 where zerosBeforeSecondWrite < 10:
            zerosBeforeSecondWrite += 1
        default:
            writeResults.append(len)
            acceptedChunks.append(Array(UnsafeBufferPointer(start: buffer, count: len)))
            return len
        }
        writeResults.append(0)
        return 0
    }
}

func probe_Foundation_JSONSerialization_write_stream_zero_across_chunks(_ r: Recorder) {
    let stream = ChunkRetryStream(toMemory: ())
    stream.open()
    defer { stream.close() }

    var error: NSError?
    let count = JSONSerialization.writeJSONObject([123], to: stream, options: [], error: &error)
    r.record("writeResults", stream.writeResults)
    r.record("acceptedChunks", stream.acceptedChunks)
    r.record("count", count)
    r.record("errorDomain", error?.domain)
    r.record("errorCode", error?.code)
}
