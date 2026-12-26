// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_identifier_copies(_ r: Recorder) {
    func bitmap(_ w: Int, _ h: Int, _ gray: UInt8 = 120) -> CGImage {
        let bytes = [UInt8]((0..<w*h).flatMap { _ -> [UInt8] in [gray, 60, 20, 255] })
        return CGImage(width: w, height: h, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: w*4,
                       space: CGColorSpace(name: CGColorSpace.sRGB)!,
                       bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                       provider: CGDataProvider(data: Data(bytes) as CFData)!, decode: nil,
                       shouldInterpolate: false, intent: .defaultIntent)!
    }
    // A new directory that serves as a bundle holding one loose PNG file.
    let directory = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent("nashi_probe_identifier_copies")
    try? FileManager.default.removeItem(at: directory)
    defer { try? FileManager.default.removeItem(at: directory) }
    let file = directory.appendingPathComponent("identifier_copies.png")
    do {
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try UIImage(cgImage: bitmap(10, 8)).pngData()!.write(to: file)
    } catch { r.record("written", false); return }
    let bundle = Bundle(url: directory)!
    func copies(_ label: String, _ source: UIImage) {
        source.accessibilityIdentifier = label + "-id"
        // A symbol or named image can be shared by the process, so the value is taken back.
        defer { source.accessibilityIdentifier = nil }
        r.record(label + "Source", source.accessibilityIdentifier as Any?)
        let dark = UITraitCollection(userInterfaceStyle: .dark).imageConfiguration
        let results: [(String, UIImage?)] = [
            ("renderingMode", source.withRenderingMode(.alwaysTemplate)),
            ("sameRenderingMode", source.withRenderingMode(source.renderingMode)),
            ("tint", source.withTintColor(.red)),
            ("traitConfiguration", source.withConfiguration(dark)),
            ("symbolConfiguration", source.withConfiguration(UIImage.SymbolConfiguration(pointSize: 30))),
            ("resizable", source.resizableImage(withCapInsets: UIEdgeInsets(top: 1, left: 1, bottom: 1, right: 1))),
            ("flipped", source.withHorizontallyFlippedOrientation()),
            ("thumbnail", source.preparingThumbnail(of: CGSize(width: 5, height: 4)))
        ]
        for (name, copy) in results {
            r.record(label + "_" + name + "Made", copy != nil)
            guard let copy else { continue }
            r.record(label + "_" + name, copy.accessibilityIdentifier as Any?)
            r.record(label + "_" + name + "Relation", [copy === source, copy.isEqual(source)])
        }
    }
    copies("bitmap", UIImage(cgImage: bitmap(10, 8)))
    if let named = UIImage(named: "identifier_copies", in: bundle, compatibleWith: nil) { copies("named", named) }
    if let symbol = UIImage(systemName: "paperclip") { copies("system", symbol) }
    // Both directions of equality with a resizable copy, without any identifier and with one.
    let insets = [("inset", UIEdgeInsets(top: 1, left: 1, bottom: 1, right: 1)), ("zeroInset", UIEdgeInsets.zero)]
    for (name, inset) in insets {
        let plain = UIImage(cgImage: bitmap(10, 8))
        let early = plain.resizableImage(withCapInsets: inset)
        r.record("plain_" + name, [plain.isEqual(early), early.isEqual(plain)])
        plain.accessibilityIdentifier = "plain-id"
        r.record("identifiedLater_" + name, [plain.isEqual(early), early.isEqual(plain)])
        let late = plain.resizableImage(withCapInsets: inset)
        r.record("identifiedFirst_" + name, [plain.isEqual(late), late.isEqual(plain)])
    }
    let cg = bitmap(10, 8)
    let first = UIImage(cgImage: cg), second = UIImage(cgImage: cg)
    first.accessibilityIdentifier = "one"
    second.accessibilityIdentifier = "two"
    r.record("equalWithOtherIdentifiers", [first.isEqual(second), first.hash == second.hash])
}
