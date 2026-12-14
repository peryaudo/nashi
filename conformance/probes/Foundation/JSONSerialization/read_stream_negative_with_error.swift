// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class FailingInputStream: InputStream {
    private(set) var readCalls = 0

    override var streamStatus: Stream.Status { .open }
    override var streamError: Error? { NSError(domain: "ProbeInputStream", code: 42) }
    override var hasBytesAvailable: Bool { readCalls == 0 }

    override func open() {}
    override func close() {}

    override func read(_ buffer: UnsafeMutablePointer<UInt8>, maxLength len: Int) -> Int {
        readCalls += 1
        return -1
    }
}

func probe_Foundation_JSONSerialization_read_stream_negative_with_error(_ r: Recorder) {
    let stream = FailingInputStream(data: Data())
    stream.open()
    defer { stream.close() }

    do {
        _ = try JSONSerialization.jsonObject(with: stream, options: [])
        r.record("threw", false)
    } catch {
        let error = error as NSError
        let underlyingError = error.userInfo[NSUnderlyingErrorKey] as? NSError
        r.record("threw", true)
        r.record("errorDomain", error.domain)
        r.record("errorCode", error.code)
        r.record("debugDescription", error.userInfo[NSDebugDescriptionErrorKey] as? String)
        r.record("underlyingErrorDomain", underlyingError?.domain)
        r.record("underlyingErrorCode", underlyingError?.code)
    }
    r.record("readCalls", stream.readCalls)
}
