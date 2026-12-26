// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private let columns = [2, 40, 70, 90, 100, 106, 108, 109, 110, 111, 114, 120, 125, 135, 160]

/// Premultiplied RGBA at `columns` of the middle row of a 320 by 240 picture with the view in the middle.
@MainActor
private func row<V: View>(_ content: V) -> [[Int]] {
    let size = CGSize(width: 320, height: 240)
    let host = UIHostingController(rootView: content
        .frame(width: size.width, height: size.height)
        .ignoresSafeArea())
    let window = UIWindow(frame: CGRect(origin: .zero, size: size))
    window.overrideUserInterfaceStyle = .light
    window.backgroundColor = .clear
    window.rootViewController = host
    host.view.backgroundColor = .clear
    defer {
        window.isHidden = true
        window.rootViewController = nil
    }
    window.makeKeyAndVisible()
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.05)
    window.layoutIfNeeded()

    let format = UIGraphicsImageRendererFormat()
    format.scale = 1
    format.opaque = false
    format.preferredRange = .standard
    let output = UIGraphicsImageRenderer(size: size, format: format).image { _ in
        _ = host.view.drawHierarchy(in: host.view.bounds, afterScreenUpdates: true)
    }
    let width = Int(size.width)
    let height = Int(size.height)
    guard let drawn = output.cgImage,
          let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8,
                                  bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue),
          let data = context.data else { return [] }
    context.setBlendMode(.copy)
    context.draw(drawn, in: CGRect(origin: .zero, size: size))
    let bytes = data.assumingMemoryBound(to: UInt8.self)
    let values = columns.map { x -> [Int] in
        let offset = (height / 2) * context.bytesPerRow + x * 4
        return (0..<4).map { Int(bytes[offset + $0]) }
    }
    withExtendedLifetime(context) {}
    return values
}

@MainActor
private let picture: UIImage = {
    let format = UIGraphicsImageRendererFormat()
    format.scale = 1
    format.preferredRange = .standard
    return UIGraphicsImageRenderer(size: CGSize(width: 100, height: 60), format: format).image { context in
        UIColor(red: 0.9, green: 0.45, blue: 0.1, alpha: 1).setFill()
        context.fill(CGRect(x: 0, y: 0, width: 50, height: 60))
        UIColor(red: 0.1, green: 0.55, blue: 0.6, alpha: 1).setFill()
        context.fill(CGRect(x: 50, y: 0, width: 50, height: 60))
    }
}()

@MainActor
func probe_SwiftUI_ViewBlur_image_radii(_ r: Recorder) {
    r.record("columns", columns)
    r.record("radius3Transparent", row(Image(uiImage: picture).blur(radius: 3, opaque: false)))
    r.record("radius20Transparent", row(Image(uiImage: picture).blur(radius: 20, opaque: false)))
    r.record("radius60Transparent", row(Image(uiImage: picture).blur(radius: 60, opaque: false)))
    r.record("radius3Opaque", row(Image(uiImage: picture).blur(radius: 3, opaque: true)))
    r.record("radius20Opaque", row(Image(uiImage: picture).blur(radius: 20, opaque: true)))
    r.record("radius60Opaque", row(Image(uiImage: picture).blur(radius: 60, opaque: true)))
}
