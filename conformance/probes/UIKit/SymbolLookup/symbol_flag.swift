// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_symbol_flag(_ r: Recorder) {
    func sym(_ name: String, _ c: UIImage.SymbolConfiguration? = nil) -> UIImage? {
        UIImage(systemName: name, withConfiguration: c)
    }
    func bitmap() -> UIImage {
        let bytes = [UInt8](repeating: 255, count: 12 * 8 * 4)
        let cg = CGImage(width: 12, height: 8, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: 48,
                         space: CGColorSpace(name: CGColorSpace.sRGB)!,
                         bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                         provider: CGDataProvider(data: Data(bytes) as CFData)!, decode: nil,
                         shouldInterpolate: false, intent: .defaultIntent)!
        return UIImage(cgImage: cg)
    }
    r.record("symbol", sym("trash")!.isSymbolImage)
    r.record("configured", sym("trash", UIImage.SymbolConfiguration(pointSize: 30))!.isSymbolImage)
    r.record("bitmap", bitmap().isSymbolImage)
    r.record("empty", UIImage().isSymbolImage)
}
