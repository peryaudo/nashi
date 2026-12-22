// SPDX-License-Identifier: Apache-2.0

// The current-context stack and the older image-context functions, from
// docs/spec/UIKit/UIGraphicsImageRenderer.md (D21–D29, U14, U37–U44).
import Foundation
import CoreGraphics
internal import NashiRuntime

private struct GraphicsEntry {
    let context: CGContext
    // Non-nil for a context whose contents can be read as an image.
    let imageScale: CGFloat?
}

private final class GraphicsStack {
    var entries: [GraphicsEntry] = []
    private static let key = "Nashi.UIKit.graphicsStack"

    // Each thread has its own stack (U43).
    static var current: GraphicsStack {
        if let stack = Thread.current.threadDictionary[key] as? GraphicsStack { return stack }
        let stack = GraphicsStack()
        Thread.current.threadDictionary[key] = stack
        return stack
    }
}

// The pinned screen's scale (memo U1), which a scale of zero stands for.
internal func nashiGraphicsScale(_ scale: CGFloat) -> CGFloat { scale == 0 ? 3 : scale }

// Whole pixels covering `length` points (U9), or nil beyond what a bitmap holds here.
internal func nashiPixelCount(_ length: CGFloat, _ scale: CGFloat) -> Int? {
    let pixels = (length * scale).rounded(.up)
    guard pixels >= 1, pixels <= CGFloat(1 << 20) else { return nil }
    return Int(pixels)
}

internal func nashiPushContext(_ context: CGContext, imageScale: CGFloat?) {
    GraphicsStack.current.entries.append(GraphicsEntry(context: context, imageScale: imageScale))
}

public func UIGraphicsGetCurrentContext() -> CGContext? { GraphicsStack.current.entries.last?.context }

public func UIGraphicsPushContext(_ context: CGContext) { nashiPushContext(context, imageScale: nil) }

public func UIGraphicsPopContext() { _ = GraphicsStack.current.entries.popLast() }

public func UIGraphicsBeginImageContext(_ size: CGSize) {
    UIGraphicsBeginImageContextWithOptions(size, false, 1)
}

public func UIGraphicsBeginImageContextWithOptions(_ size: CGSize, _ opaque: Bool, _ scale: CGFloat) {
    // Memo, "Ended the process".
    precondition(size.width > 0 && size.height > 0 && scale >= 0,
                 "UIGraphicsBeginImageContextWithOptions needs a positive size and a scale of zero or more")
    let pixelScale = nashiGraphicsScale(scale)
    let alpha = opaque ? CGImageAlphaInfo.noneSkipFirst : .premultipliedFirst
    guard let width = nashiPixelCount(size.width, pixelScale), let height = nashiPixelCount(size.height, pixelScale),
          let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0,
                                  space: CGColorSpaceCreateDeviceRGB(),
                                  bitmapInfo: alpha.rawValue | CGBitmapInfo.byteOrder32Little.rawValue) else {
        nashiUnimplemented("UIGraphicsBeginImageContextWithOptions(_:_:_:) bitmap")
    }
    context.hasOwnedBaseSpace = true
    context.translateBy(x: 0, y: CGFloat(height))
    context.scaleBy(x: pixelScale, y: -pixelScale)
    nashiPushContext(context, imageScale: pixelScale)
}

public func UIGraphicsGetImageFromCurrentImageContext() -> UIImage? {
    guard let entry = GraphicsStack.current.entries.last, let scale = entry.imageScale else { return nil }
    guard let image = entry.context.makeImage() else {
        nashiUnimplemented("UIGraphicsGetImageFromCurrentImageContext() image")
    }
    return UIImage(cgImage: image, scale: scale, orientation: .up)
}

public func UIGraphicsEndImageContext() {
    if GraphicsStack.current.entries.last?.imageScale != nil { UIGraphicsPopContext() }
}
