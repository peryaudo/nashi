// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_packed_gray_quantization(_ r: Recorder) {
    let destinations: [[UInt8]] = [
        [0, 0], [1, 1], [1, 2], [2, 3], [63, 127], [127, 128],
        [73, 153], [128, 254], [253, 254], [17, 255], [255, 255]
    ]
    let grays: [CGFloat] = [0, 0.47, 1]
    let colorAlphas: [CGFloat] = [0, 0.5 / 255, 1.0 / 255, 2.0 / 255, 0.17, 0.4, 0.5, 0.73, 254.0 / 255, 1]
    let globalAlphas: [CGFloat] = [0, 1.0 / 255, 0.17, 0.5, 0.91, 1]
    let tile = 4
    let halfWidth = tile * destinations.count
    let width = 2 * halfWidth
    let height = tile * grays.count * colorAlphas.count * globalAlphas.count
    let stride = width * 2
    let space = CGColorSpaceCreateDeviceGray()
    let memory = UnsafeMutableRawPointer.allocate(byteCount: stride * height, alignment: 32)
    defer { memory.deallocate() }
    let bytes = memory.initializeMemory(as: UInt8.self, repeating: 0, count: stride * height)
    let layouts: [UInt32] = [1, 5]
    for layout in layouts {
        for row in 0..<height {
            for x in 0..<width {
                let pixel = destinations[(x / tile) % destinations.count]
                bytes[row * stride + 2 * x] = pixel[0]
                bytes[row * stride + 2 * x + 1] = pixel[1]
            }
        }
        let c = CGContext(data: memory, width: width, height: height, bitsPerComponent: 8, bytesPerRow: stride, space: space, bitmapInfo: layout)
        r.record("\(layout).created", c != nil)
        guard let c else { continue }
        var band = 0
        for (grayIndex, gray) in grays.enumerated() {
            for (colorIndex, colorAlpha) in colorAlphas.enumerated() {
                for (globalIndex, globalAlpha) in globalAlphas.enumerated() {
                    let y = band * tile
                    c.setFillColor(gray: gray, alpha: colorAlpha)
                    c.setAlpha(globalAlpha)
                    c.setBlendMode(.normal)
                    c.fill(CGRect(x: 0, y: y, width: halfWidth, height: tile))
                    c.setBlendMode(.copy)
                    c.fill(CGRect(x: halfWidth, y: y, width: halfWidth, height: tile))

                    let rowOffset = (height - 1 - (y + tile / 2)) * stride
                    func pixels(start: Int) -> [[Int]] {
                        destinations.indices.map { index in
                            let offset = rowOffset + 2 * (start + tile * index + tile / 2)
                            return [Int(bytes[offset]), Int(bytes[offset + 1])]
                        }
                    }
                    let key = "\(layout).\(grayIndex).\(colorIndex).\(globalIndex)"
                    r.record(key + ".normal", pixels(start: 0))
                    r.record(key + ".copy", pixels(start: halfWidth))
                    band += 1
                }
            }
        }
        withExtendedLifetime(c) {}
    }
}
