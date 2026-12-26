// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_asset_unregister(_ r: Recorder) {
    func bitmap(_ w: Int, _ h: Int, _ gray: UInt8 = 120) -> CGImage {
        let bytes = [UInt8]((0..<w*h).flatMap { _ -> [UInt8] in [gray, 60, 20, 255] })
        return CGImage(width: w, height: h, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: w*4,
                       space: CGColorSpace(name: CGColorSpace.sRGB)!,
                       bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                       provider: CGDataProvider(data: Data(bytes) as CFData)!, decode: nil,
                       shouldInterpolate: false, intent: .defaultIntent)!
    }
    let light = UITraitCollection(userInterfaceStyle: .light)
    let dark = UITraitCollection(userInterfaceStyle: .dark)
    let lightImage = UIImage(cgImage: bitmap(8, 8, 200))
    let darkImage = UIImage(cgImage: bitmap(12, 12, 40))
    let asset = UIImageAsset()
    func row(_ traits: UITraitCollection) -> [String: Any] {
        // Optional, so that an answer of no object can be recorded.
        let found: UIImage? = asset.image(with: traits)
        guard let found else { return ["nil": true] }
        return ["nil": false, "width": Double(found.size.width), "light": found === lightImage,
                "dark": found === darkImage, "asset": found.imageAsset === asset]
    }
    let queries: [(String, UITraitCollection)] = [
        ("light", light), ("dark", dark), ("unspecified", UITraitCollection(userInterfaceStyle: .unspecified)),
        ("scaleOnly", UITraitCollection(displayScale: 3)),
        ("darkScale", UITraitCollection(traitsFrom: [dark, UITraitCollection(displayScale: 3)]))
    ]
    func state(_ label: String) {
        for (name, traits) in queries { r.record(label + "_" + name, row(traits)) }
        r.record(label + "_registeredAssets", [lightImage, darkImage].map { image -> [Bool] in
            [image.imageAsset == nil, image.imageAsset === asset]
        })
    }
    asset.register(lightImage, with: light)
    asset.register(darkImage, with: dark)
    asset.unregister(imageWith: dark)
    state("darkRemoved")
    asset.unregister(imageWith: light)
    state("bothRemoved")
}
