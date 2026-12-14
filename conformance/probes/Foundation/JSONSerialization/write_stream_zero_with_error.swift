// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class FailingStream: OutputStream {
    private(set) var writeCalls = 0

    override var streamStatus: Stream.Status { .open }
    override var streamError: Error? { NSError(domain: "ProbeOutputStream", code: 42) }
    override var hasSpaceAvailable: Bool { true }

    override func open() {}
    override func close() {}

    override func write(_ buffer: UnsafePointer<UInt8>, maxLength len: Int) -> Int {
        writeCalls += 1
        // End any retry after one zero-byte write.
        return writeCalls == 1 ? 0 : -1
    }
}

func probe_Foundation_JSONSerialization_write_stream_zero_with_error(_ r: Recorder) {
    let stream = FailingStream(toMemory: ())
    stream.open()
    defer { stream.close() }

    var error: NSError?
    let count = JSONSerialization.writeJSONObject([1], to: stream, options: [], error: &error)
    r.record("writeCalls", stream.writeCalls)
    r.record("count", count)
    r.record("errorDomain", error?.domain)
    r.record("errorCode", error?.code)
}
