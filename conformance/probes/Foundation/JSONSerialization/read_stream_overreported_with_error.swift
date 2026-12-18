// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class OverreportingInputStream: InputStream {
    private(set) var readCalls = 0

    override var streamStatus: Stream.Status { .open }
    override var streamError: Error? { NSError(domain: "ProbeInputStream", code: 42) }
    override var hasBytesAvailable: Bool { readCalls == 0 }

    override func open() {}
    override func close() {}

    override func read(_ buffer: UnsafeMutablePointer<UInt8>, maxLength len: Int) -> Int {
        readCalls += 1
        guard readCalls == 1, len > 0 else { return 0 }
        let bytes = Array("[1]".utf8)
        for index in 0..<len {
            buffer[index] = index < bytes.count ? bytes[index] : 32
        }
        return len + 1
    }
}

func probe_Foundation_JSONSerialization_read_stream_overreported_with_error(_ r: Recorder) {
    let stream = OverreportingInputStream(data: Data())
    stream.open()
    defer { stream.close() }

    do {
        let value = try JSONSerialization.jsonObject(with: stream, options: [])
        r.record("threw", false)
        r.record("value", value)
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
