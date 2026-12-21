// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_AccessibilityBasics_image_view_content(_ r: Recorder) {
    func rectValues(_ rect: CGRect) -> [Double] {
        [Double(rect.origin.x), Double(rect.origin.y), Double(rect.width), Double(rect.height)]
    }
    let original = UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.keyWindow }.first
    let fallback = original == nil ? UIWindow(frame: UIScreen.main.bounds) : nil
    if let fallback {
        fallback.rootViewController = UIViewController()
        fallback.makeKeyAndVisible()
    }
    defer {
        fallback?.isHidden = true
        fallback?.rootViewController = nil
    }
    guard let root = (original ?? fallback)?.rootViewController else {
        r.record("rootAvailable", false)
        return
    }
    r.record("rootAvailable", true)
    let view = UIImageView()
    view.frame = CGRect(x: 20, y: 40, width: 160, height: 44)
    root.view.addSubview(view)
    defer { view.removeFromSuperview() }
    root.view.layoutIfNeeded()
    r.record("empty.element", view.isAccessibilityElement)
    r.record("empty.label", view.accessibilityLabel)
    r.record("empty.value", view.accessibilityValue)
    r.record("empty.traits", view.accessibilityTraits.rawValue)
    r.record("empty.frame", rectValues(view.accessibilityFrame), as: .geometry)
    let bytes: [UInt8] = [255, 0, 0, 255]
    let image = CGImage(width: 1, height: 1, bitsPerComponent: 8, bitsPerPixel: 32,
                        bytesPerRow: 4, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                        bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                        provider: CGDataProvider(data: Data(bytes) as CFData)!, decode: nil,
                        shouldInterpolate: false, intent: .defaultIntent)!
    view.image = UIImage(cgImage: image)
    r.record("image.element", view.isAccessibilityElement)
    r.record("image.label", view.accessibilityLabel)
    r.record("image.value", view.accessibilityValue)
    r.record("image.traits", view.accessibilityTraits.rawValue)
    r.record("image.frame", rectValues(view.accessibilityFrame), as: .geometry)
}
