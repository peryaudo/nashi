// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class ZeroWithoutSpaceStream: OutputStream {
    private(set) var writeCalls = 0
    private(set) var bytes: [UInt8] = []

    override var streamStatus: Stream.Status { .open }
    override var streamError: Error? { nil }
    override var hasSpaceAvailable: Bool { writeCalls != 1 }

    override func open() {}
    override func close() {}

    override func write(_ buffer: UnsafePointer<UInt8>, maxLength len: Int) -> Int {
        writeCalls += 1
        guard writeCalls > 1 else { return 0 }
        bytes.append(contentsOf: UnsafeBufferPointer(start: buffer, count: len))
        return len
    }
}

func probe_Foundation_JSONSerialization_write_stream_zero_without_space(_ r: Recorder) {
    let stream = ZeroWithoutSpaceStream(toMemory: ())
    stream.open()
    defer { stream.close() }

    var error: NSError?
    let count = JSONSerialization.writeJSONObject([1], to: stream, options: [], error: &error)
    r.record("writeCalls", stream.writeCalls)
    r.record("bytes", stream.bytes)
    r.record("count", count)
    r.record("errorDomain", error?.domain)
    r.record("errorCode", error?.code)
}
