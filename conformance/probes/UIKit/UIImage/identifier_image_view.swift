// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_identifier_image_view(_ r: Recorder) {
    func bitmap(_ w: Int, _ h: Int, _ gray: UInt8 = 120) -> CGImage {
        let bytes = [UInt8]((0..<w*h).flatMap { _ -> [UInt8] in [gray, 60, 20, 255] })
        return CGImage(width: w, height: h, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: w*4,
                       space: CGColorSpace(name: CGColorSpace.sRGB)!,
                       bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                       provider: CGDataProvider(data: Data(bytes) as CFData)!, decode: nil,
                       shouldInterpolate: false, intent: .defaultIntent)!
    }
    func named(_ text: String) -> UIImage {
        let image = UIImage(cgImage: bitmap(10, 8))
        image.accessibilityIdentifier = text
        return image
    }
    let initialized = UIImageView(image: named("initial"))
    r.record("initialized", initialized.accessibilityIdentifier as Any?)
    let assigned = UIImageView()
    assigned.image = named("assigned")
    r.record("assigned", assigned.accessibilityIdentifier as Any?)
    assigned.highlightedImage = named("highlighted")
    assigned.isHighlighted = true
    r.record("highlighted", assigned.accessibilityIdentifier as Any?)
    assigned.accessibilityIdentifier = "view"
    r.record("written", [assigned.accessibilityIdentifier ?? "nil", assigned.image?.accessibilityIdentifier ?? "nil"])
    assigned.image = named("replacement")
    r.record("replaced", assigned.accessibilityIdentifier as Any?)
}
