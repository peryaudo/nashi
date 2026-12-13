// SPDX-License-Identifier: Apache-2.0
// N10: a binary write to an OutputStream subclass whose write returns -1 and leaves streamError nil: the count and the error stored.
import Foundation
import ProbeKit

private final class FailingStream: OutputStream {
    override var streamStatus: Stream.Status { .open }
    override var streamError: Error? { nil }
    override var hasSpaceAvailable: Bool { true }
    override func open() {}
    override func close() {}
    override func write(_ buffer: UnsafePointer<UInt8>, maxLength len: Int) -> Int { -1 }
}

func probe_Foundation_PropertyList_s6_binary_stream_failure_without_error(_ r: Recorder) {
    let s = FailingStream(toMemory: ())
    var err: NSError? = nil
    let n = PropertyListSerialization.writePropertyList(["a", "b"], to: s, format: .binary, options: 0, error: &err)
    r.record("count", n)
    r.record("error_set", err != nil)
    r.record("domain", err?.domain)
    r.record("code", err?.code)
    r.record("is_write_stream", err?.code == NSPropertyListWriteStreamError)
}
