// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class PartialWriteRetryStream: OutputStream {
    private var zerosBeforeProgress = 0
    private var zerosAfterProgress = 0
    private(set) var acceptedBytes: [UInt8] = []
    private(set) var writeResults: [Int] = []

    override var streamStatus: Stream.Status { .open }
    override var streamError: Error? { nil }
    override var hasSpaceAvailable: Bool { true }

    override func open() {}
    override func close() {}

    override func write(_ buffer: UnsafePointer<UInt8>, maxLength len: Int) -> Int {
        let acceptedCount: Int
        switch acceptedBytes.count {
        case 1 where len > 1 && zerosBeforeProgress < 10:
            zerosBeforeProgress += 1
            acceptedCount = 0
        case 1 where len > 1:
            acceptedCount = 1
        case 2 where zerosAfterProgress < 2:
            zerosAfterProgress += 1
            acceptedCount = 0
        default:
            acceptedCount = len
        }
        writeResults.append(acceptedCount)
        acceptedBytes.append(contentsOf: UnsafeBufferPointer(start: buffer, count: acceptedCount))
        return acceptedCount
    }
}

func probe_Foundation_JSONSerialization_write_stream_zero_after_partial_write(_ r: Recorder) {
    let stream = PartialWriteRetryStream(toMemory: ())
    stream.open()
    defer { stream.close() }

    var error: NSError?
    let count = JSONSerialization.writeJSONObject([123], to: stream, options: [], error: &error)
    r.record("writeResults", stream.writeResults)
    r.record("acceptedBytes", stream.acceptedBytes)
    r.record("count", count)
    r.record("errorDomain", error?.domain)
    r.record("errorCode", error?.code)
}
