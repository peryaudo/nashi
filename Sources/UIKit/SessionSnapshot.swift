// SPDX-License-Identifier: Apache-2.0

import Foundation
import CoreGraphics
import QuartzCore
internal import NashiRuntime

// The session tree schema is described in docs/spec/NashiHost/SessionRequests.md.
@MainActor
internal func sessionSnapshotResponse(_ request: SessionRequest) -> SessionResponse {
    switch request {
    case .tree:
        guard let window = UIWindow.keyWindow else { return .failure("session provides no tree") }
        window.layoutIfNeeded()
        do {
            return .success(Array(try snapshot(window, in: window, path: []).utf8))
        } catch SnapshotError.field(let message) {
            return .failure(message)
        } catch {
            return .failure("session tree contains non-finite geometry or appearance")
        }
    case .screenshot:
        guard let window = UIWindow.keyWindow else { return .failure("session provides no screenshot") }
        window.layoutIfNeeded()
        return screenshot(window)
    case .elements:
        guard let window = UIWindow.keyWindow else { return .failure("session provides no tree") }
        window.layoutIfNeeded()
        do {
            return .success(Array(try snapshot(window, in: window, path: [], forInput: true).utf8))
        } catch SnapshotError.field(let message) {
            return .failure(message)
        } catch {
            return .failure("session tree contains non-finite geometry or appearance")
        }
    case .tap(let x, let y):
        guard let window = UIWindow.keyWindow else { return .failure("session has no key window") }
        let point = CGPoint(x: x, y: y)
        window.layoutIfNeeded()
        guard window.bounds.contains(point) else { return .failure("tap lies outside the key window") }
        UIApplication.shared.injectTap(at: point, in: window)
        return .success([])
    case .type(let text):
        guard let responder = UIWindow.keyWindow?.focusedResponder,
              let input = responder as? any UIKeyInput else {
            return .failure("session has no text input provider")
        }
        input.insertText(text)
        return .success([])
    case .focus(let x, let y):
        guard let window = UIWindow.keyWindow else { return .failure("session has no key window") }
        window.layoutIfNeeded()
        var candidate = window.hitTest(CGPoint(x: x, y: y), with: nil)
        while let view = candidate {
            if view is any UIKeyInput {
                guard view.becomeFirstResponder(), window.focusedResponder === view else {
                    return .failure("element refused text input focus")
                }
                return .success([])
            }
            candidate = view.superview
        }
        return .failure("element has no text input provider")
    @unknown default:
        return .failure("unknown session request")
    }
}

// LayerRender.md describes rendering in the receiver's bounds coordinates.
@MainActor
private func screenshot(_ window: UIWindow) -> SessionResponse {
    let bounds = window.bounds
    let scale = window.screen.scale
    guard scale.isFinite, scale > 0, bounds.origin.x.isFinite, bounds.origin.y.isFinite,
          let width = UInt32(exactly: (bounds.width * scale).rounded(.up)), width > 0,
          let height = UInt32(exactly: (bounds.height * scale).rounded(.up)), height > 0 else {
        return .failure("session window has invalid screenshot geometry")
    }
    let (pixelCount, overflow) = Int(width).multipliedReportingOverflow(by: Int(height))
    let (byteCount, byteOverflow) = pixelCount.multipliedReportingOverflow(by: 4)
    guard !overflow, !byteOverflow,
          let context = CGContext(data: nil, width: Int(width), height: Int(height),
                                  bitsPerComponent: 8, bytesPerRow: Int(width) * 4,
                                  space: CGColorSpaceCreateDeviceRGB(),
                                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue),
          let data = context.data else {
        return .failure("session could not allocate screenshot bitmap")
    }
    // UIKit coordinates grow downwards; bitmap-context device coordinates grow upwards.
    context.translateBy(x: 0, y: CGFloat(height))
    context.scaleBy(x: scale, y: -scale)
    context.translateBy(x: -bounds.origin.x, y: -bounds.origin.y)
    window.layer.render(in: context)
    var rgba = withExtendedLifetime(context) {
        Array(UnsafeRawBufferPointer(start: data, count: byteCount))
    }
    // PNG stores straight alpha. Preserve clear pixels and undo premultiplication elsewhere.
    for offset in stride(from: 0, to: rgba.count, by: 4) {
        let alpha = Int(rgba[offset + 3])
        if alpha > 0 && alpha < 255 {
            for channel in offset..<(offset + 3) {
                rgba[channel] = UInt8(clamping: (Int(rgba[channel]) * 255 + alpha / 2) / alpha)
            }
        }
    }
    guard let png = encodeSessionPNG(width: width, height: height, rgba: rgba) else {
        return .failure("session could not encode screenshot PNG")
    }
    return .success(png)
}

private enum SnapshotError: Error {
    case nonFinite(Double)
    case field(String)
}

// Preserve floating-point JSON literals even when a component is a whole number.
private func number(_ value: Double) throws -> String {
    guard value.isFinite else { throw SnapshotError.nonFinite(value) }
    return String(value)
}

private func numbers(_ values: [CGFloat]) throws -> String {
    "[" + (try values.map { try number(Double($0)) }).joined(separator: ",") + "]"
}

private func rect(_ value: CGRect) throws -> String {
    try numbers([value.origin.x, value.origin.y, value.size.width, value.size.height])
}

@MainActor
private func rgba(_ color: UIColor?) throws -> String {
    guard let color else { return "null" }
    var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
    guard color.getRed(&r, green: &g, blue: &b, alpha: &a) else { return "\"<unconvertible>\"" }
    return try numbers([r, g, b, a])
}

@MainActor
private func snapshot(_ view: UIView, in window: UIWindow, path: [Int], forInput: Bool = false) throws -> String {
    func field(_ name: String, _ encode: () throws -> String) throws -> String {
        do {
            return try encode()
        } catch SnapshotError.nonFinite(let value) {
            let literal = value.isNaN ? "nan" : String(value)
            throw SnapshotError.field("session tree contains non-finite \(name) (\(literal)) in \(type(of: view)) at \(path)")
        }
    }
    let name: String
    if forInput {
        name = String(describing: type(of: view))
    } else if type(of: view) == UIView.self {
        name = "UIView"
    } else if type(of: view) == UIImageView.self {
        name = "UIImageView"
    } else if type(of: view) == UIWindow.self {
        name = "UIWindow"
    } else {
        name = "<private>"
    }
    let layer = view.layer
    let t = layer.transform
    // Check intrinsic geometry before derived frames, which can inherit its non-finite components.
    let bounds = try field("bounds") { try rect(view.bounds) }
    let transform = try field("transform") {
        try numbers([t.m11, t.m12, t.m13, t.m14, t.m21, t.m22, t.m23, t.m24,
                     t.m31, t.m32, t.m33, t.m34, t.m41, t.m42, t.m43, t.m44])
    }
    let frame = try field("frame") { try rect(view.frame) }
    let rootFrame = try field("rootFrame") { try rect(view.convert(view.bounds, to: window)) }
    let alpha = try field("alpha") { try number(Double(view.alpha)) }
    let classJSON = String(decoding: try JSONEncoder().encode(name), as: UTF8.self)
    var inputFields = ""
    if forInput {
        let text = (view as? UILabel)?.text ?? (view as? UITextField)?.text
        if let text {
            inputFields = ",\"text\":" + String(decoding: try JSONEncoder().encode(text), as: UTF8.self)
        }
    }
    let node = try """
        {"class":\(classJSON)\(inputFields),"frame":\(frame),"bounds":\(bounds),
        "rootFrame":\(rootFrame),"isHidden":\(view.isHidden),
        "alpha":\(alpha),"backgroundColor":\(field("backgroundColor") { try rgba(view.backgroundColor) }),
        "tintColor":\(field("tintColor") { try rgba(view.tintColor) }),"layer":{"position":\(field("layer.position") { try numbers([layer.position.x, layer.position.y]) }),
        "bounds":\(field("bounds") { try rect(layer.bounds) }),"transform":\(transform),"cornerRadius":\(field("layer.cornerRadius") { try number(Double(layer.cornerRadius)) }),
        "opacity":\(field("alpha") { try number(Double(layer.opacity)) })},"children":[
        """
    let children = try view.subviews.enumerated().map { index, child in
        try snapshot(child, in: window, path: path + [index], forInput: forInput)
    }
    return node + children.joined(separator: ",") + "]}"
}
