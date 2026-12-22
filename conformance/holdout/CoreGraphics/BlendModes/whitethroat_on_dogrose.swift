// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BlendModes_whitethroat_on_dogrose(_ r: Recorder) {
    let grays: [CGFloat] = [0.15, 0.6, 0.95]
    let alphas: [CGFloat] = [0.3, 0.65, 0.9]
    for destination in grays {
        for destinationAlpha in alphas {
            for eighth in [1, 3, 5, 7] as [CGFloat] {
                var rows: [[[Double]]] = []
                for source in grays {
                    for sourceAlpha in alphas {
                        let c = CGContext(data: nil, width: 3, height: 1, bitsPerComponent: 8, bytesPerRow: 0,
                                          space: CGColorSpaceCreateDeviceGray(),
                                          bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
                        c.setFillColor(gray: destination, alpha: destinationAlpha)
                        c.fill(CGRect(x: 0, y: 0, width: 3, height: 1))
                        c.setBlendMode(.exclusion)
                        c.setFillColor(gray: source, alpha: sourceAlpha)
                        c.fill(CGRect(x: eighth / 8, y: 0, width: 2 - eighth / 8, height: 1))
                        let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
                        // Column 0 is the edge, column 1 is covered, column 2 is outside.
                        rows.append([0, 1, 2].map { x in [Double(bytes[2 * x]) / 255, Double(bytes[2 * x + 1]) / 255] })
                    }
                }
                r.record("destination \(Int(destination * 100)) \(Int(destinationAlpha * 100)) edge \(Int(eighth))",
                         rows, as: .sample)
            }
        }
    }
}
