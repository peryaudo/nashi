// SPDX-License-Identifier: Apache-2.0

import Foundation
import CoreGraphics
import QuartzCore
internal import NashiRuntime

// The session tree schema is described in docs/spec/NashiHost/SessionRequests.md.
@MainActor
internal func sessionSnapshotResponse(_ request: UInt8) -> SessionResponse {
    switch request {
    case 1:
        guard let window = UIWindow.keyWindow else { return .failure("session provides no tree") }
        window.layoutIfNeeded()
        do {
            return .success(Array(try snapshot(window, in: window).utf8))
        } catch {
            return .failure("session tree contains non-finite geometry or appearance")
        }
    case 2: return .failure("session provides no screenshot")
    default: return .failure("unknown session request")
    }
}

private enum SnapshotError: Error {
    case nonFinite
}

// Preserve floating-point JSON literals even when a component is a whole number.
private func number(_ value: Double) throws -> String {
    guard value.isFinite else { throw SnapshotError.nonFinite }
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
private func snapshot(_ view: UIView, in window: UIWindow) throws -> String {
    let children = try view.subviews.map { try snapshot($0, in: window) }
    // UIView and UIWindow are the currently implemented public view classes.
    let name: String
    if type(of: view) == UIView.self {
        name = "UIView"
    } else if type(of: view) == UIWindow.self {
        name = "UIWindow"
    } else {
        name = "<private>"
    }
    let layer = view.layer
    let t = layer.transform
    let transform = try numbers([t.m11, t.m12, t.m13, t.m14, t.m21, t.m22, t.m23, t.m24,
                                 t.m31, t.m32, t.m33, t.m34, t.m41, t.m42, t.m43, t.m44])
    return try """
        {"class":"\(name)","frame":\(rect(view.frame)),"bounds":\(rect(view.bounds)),
        "rootFrame":\(rect(view.convert(view.bounds, to: window))),"isHidden":\(view.isHidden),
        "alpha":\(number(Double(view.alpha))),"backgroundColor":\(rgba(view.backgroundColor)),
        "tintColor":\(rgba(view.tintColor)),"layer":{"position":\(numbers([layer.position.x, layer.position.y])),
        "bounds":\(rect(layer.bounds)),"transform":\(transform),"cornerRadius":\(number(Double(layer.cornerRadius))),
        "opacity":\(number(Double(layer.opacity)))},"children":[\(children.joined(separator: ","))]}
        """
}
