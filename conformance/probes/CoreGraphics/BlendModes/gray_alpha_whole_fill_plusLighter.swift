// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BlendModes_gray_alpha_whole_fill_plusLighter(_ r: Recorder) {
    let grays: [CGFloat] = [0, 0.2, 0.5, 0.8, 1]
    let alphas: [CGFloat] = [0, 0.25, 0.5, 0.75, 1]
    for destination in grays {
        for destinationAlpha in alphas {
            var rows: [[[Double]]] = []
            for source in grays {
                for sourceAlpha in alphas {
                    let c = CGContext(data: nil, width: 3, height: 1, bitsPerComponent: 8, bytesPerRow: 0,
                                      space: CGColorSpaceCreateDeviceGray(),
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
                    c.setFillColor(gray: destination, alpha: destinationAlpha)
                    c.fill(CGRect(x: 0, y: 0, width: 3, height: 1))
                    c.setBlendMode(.plusLighter)
                    c.setFillColor(gray: source, alpha: sourceAlpha)
                    // On pixel edges: columns 0 and 1 are covered whole, column 2 is outside.
                    c.fill(CGRect(x: 0, y: 0, width: 2, height: 1))
                    let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
                    rows.append([0, 2].map { x in [Double(bytes[2 * x]) / 255, Double(bytes[2 * x + 1]) / 255] })
                }
            }
            r.record("destination \(Int(destination * 100)) \(Int(destinationAlpha * 100))", rows, as: .sample)
        }
    }
}
