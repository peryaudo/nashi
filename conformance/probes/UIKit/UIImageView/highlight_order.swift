// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIImageView_highlight_order(_ r: Recorder) {
    func bitmap(_ kind: String = "A", scale: CGFloat = 1, orientation: UIImage.Orientation = .up) -> UIImage {
        let w = kind == "H" ? 24 : kind == "B" ? 64 : kind == "F" ? 7 : 32
        let h = kind == "H" ? 40 : kind == "B" ? 32 : kind == "F" ? 5 : kind == "N" ? 32 : 16
        let colors: [[UInt8]] = [[255,0,0,255], [0,255,0,255], [0,0,255,255], [255,255,0,255],
                                 [0,255,255,255], [255,0,255,255], [102,102,102,255], [255,102,0,255]]
        var bytes: [UInt8] = []
        for y in 0..<h {
            for x in 0..<w {
                let cell = kind == "B" ? 16 : 8
                let i = (y / cell) * 4 + x / cell
                if kind == "H" || kind == "N" {
                    let j = kind == "N" ? (y < 8 ? 0 : y < 24 ? 3 : 6) + (x < 8 ? 0 : x < 24 ? 1 : 2) : (y / 8) * 3 + x / 8
                    bytes += [UInt8(20 + j * 11), UInt8(230 - j * 9), UInt8(40 + j * 7), 255]
                } else if kind == "T" && y < 8 {
                    let alpha: UInt8 = [0,51,153,255][x / 8]
                    bytes += colors[i].prefix(3).map { UInt8(Int($0) * Int(alpha) / 255) } + [alpha]
                } else {
                    bytes += colors[i % 8]
                }
            }
        }
        let cg = CGImage(width: w, height: h, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: w * 4,
                         space: CGColorSpace(name: CGColorSpace.sRGB)!,
                         bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                         provider: CGDataProvider(data: Data(bytes) as CFData)!, decode: nil,
                         shouldInterpolate: false, intent: .defaultIntent)!
        return UIImage(cgImage: cg, scale: scale, orientation: orientation)
    }
    let canvasSize = CGSize(width: 176, height: 112)
    let root = UIView(frame: CGRect(origin: .zero, size: canvasSize))
    root.backgroundColor = .clear
    let v = UIImageView(frame: CGRect(x: 40, y: 16, width: 96, height: 80))
    root.addSubview(v)
    v.image = bitmap()
    let h = bitmap("H")
    v.isHighlighted = true
    v.highlightedImage = h
    r.samples("flagFirst", root, size: canvasSize, points: [CGPoint(x:52,y:36),CGPoint(x:76,y:36),CGPoint(x:100,y:36),CGPoint(x:124,y:36),CGPoint(x:52,y:76),CGPoint(x:76,y:76),CGPoint(x:100,y:76),CGPoint(x:124,y:76),CGPoint(x:4,y:4)])
    v.isHighlighted = false
    v.highlightedImage = nil
    v.highlightedImage = h
    v.isHighlighted = true
    r.samples("imageFirst", root, size: canvasSize, points: [CGPoint(x:52,y:36),CGPoint(x:76,y:36),CGPoint(x:100,y:36),CGPoint(x:124,y:36),CGPoint(x:52,y:76),CGPoint(x:76,y:76),CGPoint(x:100,y:76),CGPoint(x:124,y:76),CGPoint(x:4,y:4)])
}
