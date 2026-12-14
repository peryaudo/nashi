// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class FailingInputStream: InputStream {
    private var readCalls = 0

    override var streamStatus: Stream.Status { .open }
    override var streamError: Error? { nil }
    override var hasBytesAvailable: Bool { readCalls == 0 }

    override func open() {}
    override func close() {}

    override func read(_ buffer: UnsafeMutablePointer<UInt8>, maxLength len: Int) -> Int {
        readCalls += 1
        return -1
    }
}

func probe_Foundation_JSONSerialization_read_stream_negative_without_error(_ r: Recorder) {
    let stream = FailingInputStream(data: Data())
    stream.open()
    defer { stream.close() }

    // Observe the stream directly before handing it to the JSON parser.
    r.record("statusBeforeRead", stream.streamStatus.rawValue)
    r.record("hadBytesAvailable", stream.hasBytesAvailable)
    var byte: UInt8 = 0
    r.record("readResult", stream.read(&byte, maxLength: 1))
    r.record("hasStreamError", stream.streamError != nil)
}
