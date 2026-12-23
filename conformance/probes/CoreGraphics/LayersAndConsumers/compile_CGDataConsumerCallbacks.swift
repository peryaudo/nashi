// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_LayersAndConsumers_compile_CGDataConsumerCallbacks(_ r: Recorder) {
    func bitwise<T: BitwiseCopyable>(_: T.Type) {}
    func sendable<T: Sendable>(_: T.Type) {}
    bitwise(CGDataConsumerCallbacks.self)
    sendable(CGDataConsumerCallbacks.self)

    let _: CGDataConsumerPutBytesCallback.Type = (@convention(c) (UnsafeMutableRawPointer?, UnsafeRawPointer, Int) -> Int).self
    let _: CGDataConsumerReleaseInfoCallback.Type = (@convention(c) (UnsafeMutableRawPointer?) -> Void).self
    let _: () -> CGDataConsumerCallbacks = CGDataConsumerCallbacks.init
    let _: (CGDataConsumerPutBytesCallback?, CGDataConsumerReleaseInfoCallback?) -> CGDataConsumerCallbacks = CGDataConsumerCallbacks.init(putBytes:releaseConsumer:)
    let _: WritableKeyPath<CGDataConsumerCallbacks, CGDataConsumerPutBytesCallback?> = \CGDataConsumerCallbacks.putBytes
    let _: WritableKeyPath<CGDataConsumerCallbacks, CGDataConsumerReleaseInfoCallback?> = \CGDataConsumerCallbacks.releaseConsumer
    r.record("compiles", true)
}
