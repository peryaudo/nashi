// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_configuration_of_bitmap(_ r: Recorder) {
    func bitmap() -> UIImage {
        let bytes = [UInt8](repeating: 255, count: 12 * 8 * 4)
        let cg = CGImage(width: 12, height: 8, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: 48,
                         space: CGColorSpace(name: CGColorSpace.sRGB)!,
                         bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                         provider: CGDataProvider(data: Data(bytes) as CFData)!, decode: nil,
                         shouldInterpolate: false, intent: .defaultIntent)!
        return UIImage(cgImage: cg)
    }
    let i = bitmap()
    r.record("symbolConfigurationNil", i.symbolConfiguration == nil)
    r.record("configurationNil", i.configuration == nil)
    r.record("configurationIsSymbol", i.configuration is UIImage.SymbolConfiguration)
    let e = UIImage()
    r.record("emptySymbolNil", e.symbolConfiguration == nil)
    r.record("emptyConfigurationNil", e.configuration == nil)
}
