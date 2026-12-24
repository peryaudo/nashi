// SPDX-License-Identifier: Apache-2.0

internal import NashiRuntime

extension CGContext {
    /// Lets `filter` change the pixels of the current transparency layer before it is composited:
    /// premultiplied RGBA rows without padding, in the order of the device space.
    package func nashiFilterTransparencyLayer(_ filter: (UnsafeMutablePointer<UInt8>, Int, Int) -> Void) {
        guard let layer = layers.last else { nashiUnimplemented("CGContext.beginTransparencyLayer(auxiliaryInfo:)") }
        filter(layer.storage.assumingMemoryBound(to: UInt8.self), pixelWidth, pixelHeight)
    }
}
