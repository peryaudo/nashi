// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class RepeatedZeroWritesStream: OutputStream {
    private let zeroWriteLimit = 64
    private(set) var zeroWrites = 0
    private(set) var acceptedBytes: [UInt8] = []

    override var streamStatus: Stream.Status { .open }
    override var streamError: Error? { nil }
    override var hasSpaceAvailable: Bool { true }

    override func open() {}
    override func close() {}

    override func write(_ buffer: UnsafePointer<UInt8>, maxLength len: Int) -> Int {
        if zeroWrites < zeroWriteLimit {
            zeroWrites += 1
            return 0
        }
        // Accept bytes after the limit so a writer that keeps retrying can finish.
        acceptedBytes.append(contentsOf: UnsafeBufferPointer(start: buffer, count: len))
        return len
    }
}

func probe_Foundation_JSONSerialization_write_stream_repeated_zero_writes(_ r: Recorder) {
    let stream = RepeatedZeroWritesStream(toMemory: ())
    stream.open()
    defer { stream.close() }

    var error: NSError?
    let count = JSONSerialization.writeJSONObject([1], to: stream, options: [], error: &error)
    r.record("zeroWrites", stream.zeroWrites)
    r.record("acceptedBytes", stream.acceptedBytes)
    r.record("count", count)
    r.record("errorDomain", error?.domain)
    r.record("errorCode", error?.code)
}
