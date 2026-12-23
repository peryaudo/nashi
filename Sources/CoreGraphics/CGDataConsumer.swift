// SPDX-License-Identifier: Apache-2.0

// Declarations from docs/spec/CoreGraphics/LayersAndConsumers.md. `init(data:)` is declared in
// Foundation, which has NSMutableData.
public import FoundationEssentials
import Glibc
internal import NashiRuntime

public typealias CGDataConsumerPutBytesCallback =
    @convention(c) (UnsafeMutableRawPointer?, UnsafeRawPointer, Int) -> Int
public typealias CGDataConsumerReleaseInfoCallback = @convention(c) (UnsafeMutableRawPointer?) -> Void

public struct CGDataConsumerCallbacks: BitwiseCopyable, Sendable {
    public var putBytes: CGDataConsumerPutBytesCallback?
    public var releaseConsumer: CGDataConsumerReleaseInfoCallback?

    public init() {}
    public init(putBytes: CGDataConsumerPutBytesCallback?, releaseConsumer: CGDataConsumerReleaseInfoCallback?) {
        self.putBytes = putBytes
        self.releaseConsumer = releaseConsumer
    }
}

public final class CGDataConsumer: Hashable {
    private let sink: (UnsafeRawBufferPointer) -> Bool
    private let release: () -> Void

    package init(nashiSink: @escaping (UnsafeRawBufferPointer) -> Bool, release: @escaping () -> Void = {}) {
        sink = nashiSink
        self.release = release
    }

    public convenience init?(info: UnsafeMutableRawPointer?, cbks: UnsafePointer<CGDataConsumerCallbacks>) {
        // U18: the structure is copied.
        let callbacks = cbks.pointee
        self.init(nashiSink: { bytes in
            // Writing without a putBytes is not observed.
            guard let putBytes = callbacks.putBytes else { nashiUnimplemented("CGDataConsumer.init(info:cbks:)") }
            return Self.write(bytes) { putBytes(info, $0, $1) }
        }, release: { callbacks.releaseConsumer?(info) })
    }

    public convenience init?(url: CFURL) {
        // Writing to a URL that names no file is not observed.
        guard url.isFileURL else {
            self.init(nashiSink: { _ in nashiUnimplemented("CGDataConsumer.init(url:)") })
            return
        }
        // U15: the file is made or emptied now. Without O_NONBLOCK a FIFO would block.
        let descriptor = url.path.withCString { open($0, O_WRONLY | O_CREAT | O_TRUNC | O_NONBLOCK | O_CLOEXEC, 0o666) }
        guard descriptor >= 0 else { return nil }
        var status = stat()
        guard fstat(descriptor, &status) == 0, [S_IFREG, S_IFCHR].contains(status.st_mode & S_IFMT) else {
            close(descriptor)
            return nil
        }
        self.init(nashiSink: { bytes in
            Self.write(bytes) { max(0, Glibc.write(descriptor, $0, $1)) }
        }, release: { close(descriptor) })
    }

    // U17: `put` is asked for what is left until it has taken everything or takes nothing. What is
    // left is a size_t, so taking more than asked leaves a huge count, which is asked for once.
    private static func write(_ bytes: UnsafeRawBufferPointer, _ put: (UnsafeRawPointer, Int) -> Int) -> Bool {
        guard let start = bytes.baseAddress else { return true }
        var taken = 0
        while taken != bytes.count {
            let left = bytes.count &- taken
            let count = put(start + min(taken, bytes.count), left)
            guard count > 0, left > 0 else { return false }
            taken &+= count
        }
        return true
    }

    package func nashiWrite(_ bytes: [UInt8]) -> Bool { bytes.withUnsafeBytes(sink) }

    deinit { release() }

    public class var typeID: CFTypeID { UInt(bitPattern: ObjectIdentifier(CGDataConsumer.self)) }
    public static func == (lhs: CGDataConsumer, rhs: CGDataConsumer) -> Bool { lhs === rhs }
    public func hash(into hasher: inout Hasher) { hasher.combine(ObjectIdentifier(self)) }
}

extension CGContext {
    public convenience init?(consumer: CGDataConsumer, mediaBox: UnsafePointer<CGRect>?,
                             _ auxiliaryInfo: CFDictionary?) {
        nashiUnimplemented("CGContext.init(consumer:mediaBox:_:)")
    }
}
