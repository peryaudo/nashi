// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
#if canImport(Darwin)
import CoreFoundation
#endif
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIImage_image_view_asset_appearance(_ r: Recorder) {
    func bitmap(_ side: Int, _ gray: UInt8) -> CGImage {
        let bytes = [UInt8]((0..<side*side).flatMap { _ -> [UInt8] in [gray, 60, 20, 255] })
        return CGImage(width: side, height: side, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: side*4,
                       space: CGColorSpace(name: CGColorSpace.sRGB)!,
                       bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                       provider: CGDataProvider(data: Data(bytes) as CFData)!, decode: nil,
                       shouldInterpolate: false, intent: .defaultIntent)!
    }
    let light = UITraitCollection(userInterfaceStyle: .light)
    let dark = UITraitCollection(userInterfaceStyle: .dark)
    let lightCG = bitmap(8, 200), darkCG = bitmap(12, 40)
    let lightImage = UIImage(cgImage: lightCG), darkImage = UIImage(cgImage: darkCG)
    let asset = UIImageAsset()
    asset.register(lightImage, with: light)
    asset.register(darkImage, with: dark)
    let fromLight: UIImage? = asset.image(with: light)
    let fromDark: UIImage? = asset.image(with: dark)

    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 160, height: 160))
    window.overrideUserInterfaceStyle = .light
    window.isHidden = false
    defer { window.isHidden = true }

    func row(_ view: UIImageView, _ assigned: UIImage?) -> [String: Any] {
        let contents = view.layer.contents
        #if !canImport(Darwin)
        let cg = contents as? CGImage
        #else
        let cg: CGImage?
        if let contents, CFGetTypeID(contents as CFTypeRef) == CGImage.typeID {
            cg = (contents as! CGImage)
        } else {
            cg = nil
        }
        #endif
        return ["contentsWidth": cg.map { [$0.width] } ?? [], "lightContents": cg === lightCG,
                "darkContents": cg === darkCG, "imageWidth": view.image.map { [Double($0.size.width)] } ?? [],
                "sameImage": view.image === assigned, "intrinsic": Double(view.intrinsicContentSize.width)]
    }
    let cases: [(String, UIImage?)] = [
        ("registeredLight", lightImage), ("registeredDark", darkImage),
        ("retrievedLight", fromLight), ("retrievedDark", fromDark)
    ]
    for (label, image) in cases {
        let view = UIImageView(frame: CGRect(x: 0, y: 0, width: 40, height: 40))
        view.image = image
        window.addSubview(view)
        let styles: [(String, UIUserInterfaceStyle)] = [
            ("initial", .unspecified), ("dark", .dark), ("light", .light), ("darkAgain", .dark), ("inherited", .unspecified)
        ]
        for (step, style) in styles {
            view.overrideUserInterfaceStyle = style
            view.layoutIfNeeded()
            view.layer.displayIfNeeded()
            ProbeRunLoop.turn(1)
            r.record(label + "_" + step, row(view, image))
        }
        view.removeFromSuperview()
    }
}
