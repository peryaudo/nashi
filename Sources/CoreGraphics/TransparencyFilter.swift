// SPDX-License-Identifier: Apache-2.0

internal import NashiRuntime

extension CGContext {
    /// Lets `filter` change the pixels of the current transparency layer before it is composited:
    /// premultiplied RGBA rows without padding, in the order of the device space.
    package func nashiFilterTransparencyLayer(_ filter: (UnsafeMutablePointer<UInt8>, Int, Int) -> Void) {
        guard let layer = layers.last else { nashiUnimplemented("CGContext.beginTransparencyLayer(auxiliaryInfo:)") }
        filter(layer.storage.assumingMemoryBound(to: UInt8.self), pixelWidth, pixelHeight)
    }

    /// Composites premultiplied RGBA rows, top first, source over, on whole device pixels from
    /// `(x, y)`, y up, within the clip, as `draw(_:in:)` of an image of them would and many times
    /// faster. False, with nothing drawn, for a context or a state that needs `draw(_:in:)`.
    package func nashiComposite(_ pixels: UnsafePointer<UInt8>, rowBytes: Int, x: Int, y: Int,
                                width: Int, height: Int) -> Bool {
        let info = drawingAlphaInfo, little = drawingLittleEndian
        let last = info == .premultipliedLast && !little
        let first = (info == .premultipliedFirst || info == .noneSkipFirst) && little
        guard storedBitsPerComponent == 8, drawingPixelBytes == 4, last || first,
              state.blend == .normal, state.alpha == 1, state.shadow == nil, state.imageClip == nil else { return false }
        let target = drawingStorage.assumingMemoryBound(to: UInt8.self)
        let top = pixelHeight - y - height
        let rows = max(0, -top)..<max(max(0, -top), min(height, pixelHeight - top))
        let columns = max(0, -x)..<max(max(0, -x), min(width, pixelWidth - x))
        let places = first ? [2, 1, 0, 3] : [0, 1, 2, 3]
        func composite(_ clip: UnsafeMutablePointer<UInt8>?) {
            for row in rows {
                var source = pixels + row * rowBytes + columns.lowerBound * 4
                var destination = target + (top + row) * drawingStride + (x + columns.lowerBound) * 4
                var covered = clip.map { $0 + (top + row) * pixelWidth + x + columns.lowerBound }
                for _ in columns {
                    let coverage = covered.map { Int($0.pointee) } ?? 255
                    if coverage != 0 && source[3] != 0 {
                        let alpha = (Int(source[3]) * coverage + 127) / 255
                        for channel in 0..<4 {
                            let place = places[channel]
                            let value = (Int(source[channel]) * coverage + 127) / 255
                                + (Int(destination[place]) * (255 - alpha) + 127) / 255
                            destination[place] = UInt8(min(255, value))
                        }
                    }
                    source += 4
                    destination += 4
                    if covered != nil { covered! += 1 }
                }
            }
        }
        if var clip = state.clip {
            clip.withUnsafeMutableBufferPointer { composite($0.baseAddress) }
        } else {
            composite(nil)
        }
        painted = true
        return true
    }
}
