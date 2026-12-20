// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import UIKit
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIImageView_highlight_replacement(_ r: Recorder) {
    func bitmap(_ rgba: [UInt8]) -> UIImage {
        let bytes = Array(repeating: rgba, count: 64).flatMap { $0 }
        let cg = CGImage(width: 8, height: 8, bitsPerComponent: 8, bitsPerPixel: 32,
                         bytesPerRow: 32, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                         bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                         provider: CGDataProvider(data: Data(bytes) as CFData)!, decode: nil,
                         shouldInterpolate: false, intent: .defaultIntent)!
        return UIImage(cgImage: cg)
    }
    let ordinary = bitmap([255, 0, 0, 255])
    let first = bitmap([0, 255, 0, 255])
    let replacement = bitmap([0, 0, 255, 255])
    let v = UIImageView(image: ordinary, highlightedImage: first)
    v.isHighlighted = true
    let size = CGSize(width: 24, height: 24)
    v.frame = CGRect(origin: .zero, size: size)

    func identity() -> [Bool] {
        let contents = v.layer.contents as AnyObject?
        return [contents == nil, contents === ordinary.cgImage,
                contents === first.cgImage, contents === replacement.cgImage]
    }
    func observe(_ key: String) {
        r.record(key + "_immediate", identity())
        v.layoutIfNeeded()
        v.layer.displayIfNeeded()
        r.record(key + "_display", identity())
        r.samples(key + "_pixels", v, size: size, points: [CGPoint(x: 12, y: 12)])
    }

    observe("initial")
    v.highlightedImage = replacement
    observe("replaced")
    v.isHighlighted = true
    observe("repeatedAfterReplacement")
    v.highlightedImage = nil
    observe("cleared")
    v.isHighlighted = true
    observe("repeatedAfterClearing")
    v.isHighlighted = false
    observe("unhighlighted")
}
