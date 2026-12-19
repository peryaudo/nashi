// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_BitmapContext_buffered_scanline_margins(_ r: Recorder) {
    let spaces = [("rgb", CGColorSpaceCreateDeviceRGB(), 4),
                  ("gray", CGColorSpaceCreateDeviceGray(), 2)]
    let width = 20
    let height = 8
    let capacity = 2048
    let memory = UnsafeMutableRawPointer.allocate(byteCount: capacity, alignment: 32)
    defer { memory.deallocate() }
    let callerBytes = memory.bindMemory(to: UInt8.self, capacity: capacity)
    for (name, space, expectedPixelBytes) in spaces {
        let minimumStride = width * expectedPixelBytes
        for stride in [0, minimumStride, minimumStride + 12, minimumStride + 48] {
            for i in 0..<capacity { callerBytes[i] = 0 }
            let key = name + "." + String(stride)
            let c = CGContext(data: memory, width: width, height: height, bitsPerComponent: 8, bytesPerRow: stride, space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
            r.record(key + ".created", c != nil)
            guard let c else { continue }
            r.record(key + ".bitsPerPixel", c.bitsPerPixel)
            r.record(key + ".stride", c.bytesPerRow)
            r.record(key + ".samePointer", c.data == memory)
            let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
            let pixelBytes = c.bitsPerPixel / 8
            let rowOffset = 4 * c.bytesPerRow
            let paddingStart = width * pixelBytes
            if paddingStart < c.bytesPerRow {
                for i in paddingStart..<c.bytesPerRow { bytes[rowOffset + i] = 173 }
            }
            c.setFillColor(red: 0.2, green: 0.6, blue: 0.9, alpha: 1)
            c.fill(CGRect(x: 0, y: 0, width: 10, height: 8))
            c.setFillColor(red: 0.2, green: 0.6, blue: 0.9, alpha: 0.4)
            c.fill(CGRect(x: 10, y: 0, width: 10, height: 8))
            let pixels = [5, 15].map { x in
                (0..<pixelBytes).map { Int(bytes[rowOffset + x * pixelBytes + $0]) }
            }
            r.record(key + ".pixels", pixels)
            let padding = paddingStart..<max(paddingStart, c.bytesPerRow)
            r.record(key + ".padding", padding.map { Int(bytes[rowOffset + $0]) })
            withExtendedLifetime(c) {}
        }
    }
}
