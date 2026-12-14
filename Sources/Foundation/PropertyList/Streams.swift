// SPDX-License-Identifier: Apache-2.0
// Stream members used by PropertyListSerialization (PropertyList.md S1–S15, S17, T, E4).
// https://developer.apple.com/documentation/foundation/stream
// https://developer.apple.com/documentation/foundation/inputstream
// https://developer.apple.com/documentation/foundation/outputstream

import FoundationEssentials
import Glibc

@objc(NSStream)
open class Stream: NSObject {
    public enum Status: UInt {
        case notOpen, opening, open, reading, writing, atEnd, closed, error
    }

    public struct PropertyKey: RawRepresentable {
        public let rawValue: String

        public init(rawValue: String) {
            self.rawValue = rawValue
        }

        public static let dataWrittenToMemoryStreamKey = PropertyKey(rawValue: "kCFStreamPropertyDataWritten")
    }

    fileprivate var state = Status.notOpen
    fileprivate var failure: NSError?
    fileprivate var memory: Data?

    fileprivate override init() { super.init() }

    open var streamStatus: Status { state }
    open var streamError: (any Error)? { failure }

    open func open() {
        if state == .notOpen { state = .open }
    }

    open func close() {
        state = .closed
    }

    open func property(forKey key: PropertyKey) -> Any? {
        guard key == .dataWrittenToMemoryStreamKey else { return nil }
        return memory.map { $0 as NSData }
    }

    fileprivate func fail(_ code: CInt) {
        failure = NSError(domain: NSPOSIXErrorDomain, code: Int(code))
        state = .error
    }
}

@objc(NSInputStream)
open class InputStream: Stream {
    private let path: String?
    private var descriptor: CInt = -1
    private var remaining: Data

    public init(data: Data) {
        remaining = data
        path = nil
        super.init()
    }

    public init?(fileAtPath path: String) {
        guard !path.utf8.contains(0) else { return nil }
        self.path = path
        remaining = Data()
        super.init()
    }

    deinit {
        if descriptor >= 0 { Glibc.close(descriptor) }
    }

    open override func open() {
        guard state == .notOpen else { return }
        if let path {
            descriptor = Glibc.open(path, O_RDONLY | O_CLOEXEC)
            guard descriptor >= 0 else {
                fail(errno)
                return
            }
        }
        super.open()
    }

    open override func close() {
        if descriptor >= 0 {
            Glibc.close(descriptor)
            descriptor = -1
        }
        super.close()
    }

    open var hasBytesAvailable: Bool {
        state == .open && (descriptor >= 0 || !remaining.isEmpty)
    }

    open func read(_ buffer: UnsafeMutablePointer<UInt8>, maxLength len: Int) -> Int {
        if state == .atEnd { return 0 }
        guard state == .open else { return -1 }
        if len <= 0 {
            // T. A zero-length read signals end of input only on a file stream.
            if len == 0 && descriptor >= 0 { state = .atEnd }
            return 0
        }
        if descriptor >= 0 {
            var count: Int
            repeat {
                count = Glibc.read(descriptor, buffer, len)
            } while count < 0 && errno == EINTR
            if count < 0 { fail(errno) }
            if count == 0 { state = .atEnd }
            return count
        }
        let count = min(remaining.count, len)
        remaining.copyBytes(to: buffer, count: count)
        remaining = remaining.dropFirst(count)
        if remaining.isEmpty { state = .atEnd }
        return count
    }
}

@objc(NSOutputStream)
open class OutputStream: Stream {
    private var buffer: UnsafeMutableBufferPointer<UInt8>?

    public init(toMemory: ()) {
        super.init()
        memory = Data()
    }

    public init(toBuffer buffer: UnsafeMutablePointer<UInt8>, capacity: Int) {
        precondition(capacity >= 0)
        self.buffer = UnsafeMutableBufferPointer(start: buffer, count: capacity)
        super.init()
    }

    var remainingBufferCapacity: Int? { buffer?.count }

    open var hasSpaceAvailable: Bool {
        state == .open && buffer?.isEmpty != true
    }

    open func write(_ bytes: UnsafePointer<UInt8>, maxLength len: Int) -> Int {
        guard state == .open, len >= 0 else { return -1 }
        if len == 0 {
            state = .atEnd
            return 0
        }
        if let buffer {
            guard len <= buffer.count else {
                fail(ENOMEM)
                return -1
            }
            buffer.baseAddress?.update(from: bytes, count: len)
            self.buffer = UnsafeMutableBufferPointer(rebasing: buffer.dropFirst(len))
        } else {
            memory!.append(bytes, count: len)
        }
        return len
    }
}
