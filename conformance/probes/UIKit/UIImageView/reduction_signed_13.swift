// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIImageView_reduction_signed_13(_ r: Recorder) {
    let size = CGSize(width: 13, height: 13)
    let points = (0..<13).map { CGPoint(x: $0, y: 13 / 2) }

    func observe(_ key: String, column: Int?, value: UInt8) {
        let row: [UInt8] = (0..<32).flatMap { x -> [UInt8] in
            let gray: UInt8 = x == column ? value : 128
            return [gray, gray, gray, 255]
        }
        let bytes = Array(repeating: row, count: 32).flatMap { $0 }
        let cg = CGImage(width: 32, height: 32, bitsPerComponent: 8, bitsPerPixel: 32,
                         bytesPerRow: 128, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                         bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                         provider: CGDataProvider(data: Data(bytes) as CFData)!, decode: nil,
                         shouldInterpolate: true, intent: .defaultIntent)!
        let v = UIImageView(frame: CGRect(origin: .zero, size: size))
        v.image = UIImage(cgImage: cg)
        v.contentMode = .scaleToFill
        r.samples(key, v, size: size, points: points)
    }

    observe("baseline", column: nil, value: 128)
    for column in 0..<32 {
        observe("white_" + String(column), column: column, value: 255)
        observe("black_" + String(column), column: column, value: 0)
    }
}
