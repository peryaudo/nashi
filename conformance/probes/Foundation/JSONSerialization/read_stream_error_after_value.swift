// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class ErrorAfterValueInputStream: InputStream {
    private let bytes = Array("[1]".utf8)
    private var offset = 0
    private(set) var didFail = false

    override var streamStatus: Stream.Status { .open }
    override var streamError: Error? {
        didFail ? NSError(domain: "ProbeInputStream", code: 42) : nil
    }
    override var hasBytesAvailable: Bool { !didFail }

    override func open() {}
    override func close() {}

    override func read(_ buffer: UnsafeMutablePointer<UInt8>, maxLength len: Int) -> Int {
        guard !didFail, len > 0 else { return 0 }
        let count = min(len, bytes.count - offset)
        guard count > 0 else {
            didFail = true
            return -1
        }
        for index in 0..<count {
            buffer[index] = bytes[offset + index]
        }
        offset += count
        return count
    }
}

func probe_Foundation_JSONSerialization_read_stream_error_after_value(_ r: Recorder) {
    let stream = ErrorAfterValueInputStream(data: Data())
    stream.open()
    defer { stream.close() }

    do {
        let value = try JSONSerialization.jsonObject(with: stream, options: [])
        r.record("threw", false)
        r.record("value", value as? [Int])
    } catch {
        let error = error as NSError
        let underlyingError = error.userInfo[NSUnderlyingErrorKey] as? NSError
        r.record("threw", true)
        r.record("errorDomain", error.domain)
        r.record("errorCode", error.code)
        r.record("underlyingErrorDomain", underlyingError?.domain)
        r.record("underlyingErrorCode", underlyingError?.code)
    }
    r.record("didFail", stream.didFail)
}
