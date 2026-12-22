// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BlendModes_gray_alpha_full_range_plusLighter(_ r: Recorder) {
    let grays: [CGFloat] = [0, 0.2, 0.5, 0.8, 1]
    let alphas: [CGFloat] = [0, 0.25, 0.5, 0.75, 1]
    for operation in ["fill", "layer end"] {
        for destination in grays {
            for destinationAlpha in alphas {
                var rows: [[[Double]]] = []
                for source in grays {
                    for sourceAlpha in alphas {
                        let c = CGContext(data: nil, width: 4, height: 1, bitsPerComponent: 8, bytesPerRow: 0,
                                          space: CGColorSpaceCreateDeviceGray(),
                                          bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
                        c.setFillColor(gray: destination, alpha: destinationAlpha)
                        c.fill(CGRect(x: 0, y: 0, width: 4, height: 1))
                        c.setBlendMode(.plusLighter)
                        if operation == "layer end" { c.beginTransparencyLayer(auxiliaryInfo: nil) }
                        c.setFillColor(gray: source, alpha: sourceAlpha)
                        // Column 0 is half covered, columns 1 and 2 are covered, column 3 is outside.
                        c.fill(CGRect(x: 0.5, y: 0, width: 2.5, height: 1))
                        if operation == "layer end" { c.endTransparencyLayer() }
                        let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
                        rows.append([0, 1, 3].map { x in [Double(bytes[2 * x]) / 255, Double(bytes[2 * x + 1]) / 255] })
                    }
                }
                r.record("\(operation) destination \(Int(destination * 100)) \(Int(destinationAlpha * 100))",
                         rows, as: .sample)
            }
        }
    }
}
