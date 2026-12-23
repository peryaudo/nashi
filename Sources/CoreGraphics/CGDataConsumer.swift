// SPDX-License-Identifier: Apache-2.0

// Declarations from docs/spec/CoreGraphics/LayersAndConsumers.md. `init(data:)` is declared in
// Foundation, which has NSMutableData.
public import FoundationEssentials
internal import NashiRuntime

public typealias CGDataConsumerPutBytesCallback =
    @convention(c) (UnsafeMutableRawPointer?, UnsafeRawPointer, Int) -> Int
public typealias CGDataConsumerReleaseInfoCallback = @convention(c) (UnsafeMutableRawPointer?) -> Void

public struct CGDataConsumerCallbacks: BitwiseCopyable, Sendable {
    public var putBytes: CGDataConsumerPutBytesCallback?
    public var releaseConsumer: CGDataConsumerReleaseInfoCallback?

    public init() { nashiUnimplemented("CGDataConsumerCallbacks.init()") }
    public init(putBytes: CGDataConsumerPutBytesCallback?, releaseConsumer: CGDataConsumerReleaseInfoCallback?) {
        nashiUnimplemented("CGDataConsumerCallbacks.init(putBytes:releaseConsumer:)")
    }
}

public final class CGDataConsumer: Hashable {
    public init?(info: UnsafeMutableRawPointer?, cbks: UnsafePointer<CGDataConsumerCallbacks>) {
        nashiUnimplemented("CGDataConsumer.init(info:cbks:)")
    }
    public init?(url: CFURL) { nashiUnimplemented("CGDataConsumer.init(url:)") }
    public class var typeID: CFTypeID { nashiUnimplemented("CGDataConsumer.typeID") }
    public static func == (lhs: CGDataConsumer, rhs: CGDataConsumer) -> Bool {
        nashiUnimplemented("CGDataConsumer.==(_:_:)")
    }
    public func hash(into hasher: inout Hasher) { nashiUnimplemented("CGDataConsumer.hash(into:)") }
}

extension CGContext {
    public convenience init?(consumer: CGDataConsumer, mediaBox: UnsafePointer<CGRect>?,
                             _ auxiliaryInfo: CFDictionary?) {
        nashiUnimplemented("CGContext.init(consumer:mediaBox:_:)")
    }
}
