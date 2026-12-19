// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_create_gray_stride_matrix(_ r: Recorder) {
    let space = CGColorSpaceCreateDeviceGray()
    let memory = UnsafeMutableRawPointer.allocate(byteCount: 1024, alignment: 32)
    defer { memory.deallocate() }
    memory.initializeMemory(as: UInt8.self, repeating: 0, count: 1024)
    let layouts: [(UInt32, [Int])] = [
        (0, [0, 19, 20, 21, 22, 52]),
        (1, [0, 38, 39, 40, 41, 42, 72]),
        (5, [0, 38, 39, 40, 41, 42, 72]),
        (7, [0, 19, 20, 21, 22, 52])
    ]
    for (alpha, strides) in layouts {
        for stride in strides {
            for caller in [false, true] {
                let key = "\(alpha).\(stride).\(caller)"
                let c = CGContext(data: caller ? memory : nil, width: 20, height: 4, bitsPerComponent: 8, bytesPerRow: stride, space: space, bitmapInfo: alpha)
                r.record(key + ".created", c != nil)
                guard let c else { continue }
                r.record(key + ".stride", c.bytesPerRow)
                if caller { r.record(key + ".samePointer", c.data == memory) }
                withExtendedLifetime(c) {}
            }
        }
    }
}
