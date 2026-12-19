// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_create_srgb_stride_matrix(_ r: Recorder) {
    let space = CGColorSpace(name: CGColorSpace.sRGB)!
    let memory = UnsafeMutableRawPointer.allocate(byteCount: 1024, alignment: 32)
    defer { memory.deallocate() }
    memory.initializeMemory(as: UInt8.self, repeating: 0, count: 1024)
    for stride in [0, 76, 79, 80, 81, 82, 83, 84, 112] {
        for caller in [false, true] {
            let key = "\(stride).\(caller)"
            let c = CGContext(data: caller ? memory : nil, width: 20, height: 4, bitsPerComponent: 8, bytesPerRow: stride, space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
            r.record(key + ".created", c != nil)
            guard let c else { continue }
            r.record(key + ".stride", c.bytesPerRow)
            if caller { r.record(key + ".samePointer", c.data == memory) }
            withExtendedLifetime(c) {}
        }
    }
}
