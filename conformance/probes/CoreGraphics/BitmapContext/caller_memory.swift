// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_caller_memory(_ r: Recorder) {
    let width = 20
    let stride = 96
    let memory = UnsafeMutableRawPointer.allocate(byteCount: stride * width, alignment: 16)
    defer { memory.deallocate() }
    let bytes = memory.bindMemory(to: UInt8.self, capacity: stride * width)
    for row in 0..<width {
        for x in 0..<width {
            let offset = row * stride + x * 4
            bytes[offset] = 32
            bytes[offset + 1] = 64
            bytes[offset + 2] = 96
            bytes[offset + 3] = 255
        }
    }
    let c = CGContext(data: memory, width: width, height: width, bitsPerComponent: 8, bytesPerRow: stride, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    r.record("samePointer", c.data == memory)
    r.record("stride", c.bytesPerRow)
    func pixel(_ x: Int, _ row: Int) -> [Double] {
        (0..<4).map { Double(bytes[row * stride + x * 4 + $0]) / 255 }
    }
    r.record("before", pixel(8, 8), as: .sample)
    c.setFillColor(red: 1, green: 0, blue: 0, alpha: 0.5)
    c.fill(CGRect(x: 4, y: 4, width: 12, height: 12))
    r.record("after", [pixel(8, 8), pixel(0, 0)], as: .sample)
    withExtendedLifetime(c) {}
}
