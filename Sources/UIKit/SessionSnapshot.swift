// SPDX-License-Identifier: Apache-2.0

import Foundation
import CoreGraphics
import QuartzCore
internal import NashiRuntime

// The answer in hand is the screen without the client; the app reacts after it is sent.
@MainActor
private func bringAccessibilityClient() {
    guard !UIView.accessibilityClientArrived else { return }
    UIView.accessibilityClientArrived = true
    SessionClock.shared?.openWindow()
    UIView.lastSessionReading = nil
    NotificationCenter.default.post(name: NSNotification.Name("NashiAccessibilityClientDidArrive"), object: nil)
}

// A plain reading brings the client when it finds the screen as the one before left it.
@MainActor
private func noteSessionReading(_ window: UIWindow) throws {
    guard !UIView.accessibilityClientArrived else { return }
    let reading = Array(try snapshot(window, in: window, forInput: false).utf8)
    if reading == UIView.lastSessionReading {
        bringAccessibilityClient()
    } else {
        UIView.lastSessionReading = reading
    }
}

// The session tree schema is described in docs/spec/NashiHost/SessionRequests.md.
@MainActor
internal func sessionSnapshotResponse(_ request: SessionRequest) -> SessionResponse {
    let application = UIApplication.shared
    switch request {
    case .tap, .focus, .type, .orientation, .fingerDown, .reaches:
        if application.isAway { return .failure("app is not in the foreground") }
    default:
        break
    }
    // What an input sets going runs on the settled clock (docs/spec/NashiHost/VirtualClock.md).
    switch request {
    case .tap, .focus, .type, .orientation, .appearance, .background, .foreground, .terminate, .fingerDown, .fingerUp:
        SessionClock.shared?.openWindow()
    default:
        break
    }
    switch request {
    case .appearance(let dark):
        DeviceAppearance.change(to: dark ? .dark : .light)
        return .success([])
    case .orientation(let landscape):
        guard application.hasLaunched else { return .failure("app has not finished launching") }
        InterfaceGeometry.turnDevice(landscape: landscape)
        return .success([])
    case .background, .foreground, .terminate:
        guard application.hasLaunched else { return .failure("app has not finished launching") }
        if case .background = request {
            application.sessionLive?.cancelTouches()
            application.enterBackground()
        } else if case .foreground = request {
            application.enterForeground()
        } else {
            application.terminate()
            // After the answer has gone out.
            DispatchQueue.main.async { exit(0) }
        }
        return .success([])
    case .audio:
        return audioResponse()
    case .tree, .elements, .unobservedTree, .clientTree:
        guard let window = UIWindow.keyWindow else { return .failure("session provides no tree") }
        window.layoutIfNeeded()
        let forInput: Bool
        if case .elements = request { forInput = true } else { forInput = false }
        do {
            let response = Array(try snapshot(window, in: window, forInput: forInput).utf8)
            switch request {
            case .unobservedTree: break
            case .clientTree: bringAccessibilityClient()
            default: try noteSessionReading(window)
            }
            return .success(response)
        } catch {
            return .failure("session could not encode tree")
        }
    case .screenshot:
        guard let window = UIWindow.keyWindow else { return .failure("session provides no screenshot") }
        window.layoutIfNeeded()
        return screenshot(window)
    case .fingerDown(let x, let y):
        guard let window = UIWindow.keyWindow else { return .failure("session has no key window") }
        window.layoutIfNeeded()
        guard window.screen.bounds.contains(CGPoint(x: x, y: y)) else { return .failure("tap lies outside the screen") }
        sessionTouches.deliver(.touch(SessionTouches.requested, .began, x: x, y: y, time: nil))
        return .success([])
    case .reaches(let x, let y):
        guard let window = UIWindow.keyWindow else { return .failure("session has no key window") }
        guard window.screen.bounds.contains(CGPoint(x: x, y: y)) else { return .failure("swipe leaves the screen") }
        return .success([])
    case .fingerUp(let x, let y):
        sessionTouches.deliver(.touch(SessionTouches.requested, .ended, x: x, y: y, time: nil))
        return .success([])
    case .tap(let x, let y):
        guard let window = UIWindow.keyWindow else { return .failure("session has no key window") }
        let point = CGPoint(x: x, y: y)
        window.layoutIfNeeded()
        guard window.screen.bounds.contains(point) else { return .failure("tap lies outside the screen") }
        // TouchEvents D15: a touch's time is on the scale of systemUptime.
        UIApplication.shared.injectTap(onScreenAt: point, otherwise: window,
                                       timestamp: ProcessInfo.processInfo.systemUptime)
        return .success([])
    case .type(let text):
        guard let input = focusedInput() else { return .failure("session has no text input provider") }
        guard deliverSessionText(text, to: input) else { return .failure("session has no text input provider") }
        return .success([])
    case .focus(let x, let y):
        guard let window = UIWindow.keyWindow else { return .failure("session has no key window") }
        window.layoutIfNeeded()
        var candidate = UIWindow.hitView(onScreenAt: CGPoint(x: x, y: y))
        while let view = candidate {
            if view is any UIKeyInput {
                // Text goes to the key window, which a tap on the element would make its own.
                view.window?.makeKey()
                guard view.becomeFirstResponder(), view.window?.focusedResponder === view else {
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

// AVFAudio is asked by name, so that UIKit does not link it. An app that does not link it gets it
// loaded here, which gives the untouched session and no players.
private func audioResponse() -> SessionResponse {
    guard dlopen("libAVFAudio.so", RTLD_NOW) != nil,
          let session = NSClassFromString("AVAudioSession") as? NSObject.Type,
          let report = session.perform(NSSelectorFromString("nashiAudioReport"))?.takeUnretainedValue() as? String,
          !report.isEmpty
    else { return .failure("session provides no audio state") }
    return .success(Array(report.utf8))
}

@MainActor
internal func focusedInput() -> (any UIKeyInput)? {
    UIWindow.keyWindow?.focusedResponder as? any UIKeyInput
}

// The screen as `nashi screenshot` shows it, for the live stream.
@MainActor
internal func sessionPicture() -> SessionPictureResult {
    guard let window = UIWindow.keyWindow else { return .none }
    window.layoutIfNeeded()
    switch bitmap(of: window) {
    case .failure(let failure): return .failure(failure.message)
    case .success(let image):
        guard let scale = UInt32(exactly: window.screen.scale) else {
            return .failure("session screen scale is not a whole number")
        }
        return .picture(SessionPicture(width: image.width, height: image.height, scale: scale,
                                       originX: Double(window.frame.minX), originY: Double(window.frame.minY),
                                       rgba: image.rgba))
    }
}

@MainActor
private func screenshot(_ window: UIWindow) -> SessionResponse {
    switch bitmap(of: window) {
    case .failure(let failure): return .failure(failure.message)
    case .success(let image):
        guard let png = encodeSessionPNG(width: image.width, height: image.height, rgba: image.rgba) else {
            return .failure("session could not encode screenshot PNG")
        }
        return .success(png)
    }
}

private struct BitmapFailure: Error { let message: String }

// LayerRender.md describes rendering in the receiver's bounds coordinates.
@MainActor
private func bitmap(of window: UIWindow) -> Result<(width: UInt32, height: UInt32, rgba: [UInt8]), BitmapFailure> {
    let bounds = window.bounds
    let scale = window.screen.scale
    guard scale.isFinite, scale > 0, bounds.origin.x.isFinite, bounds.origin.y.isFinite,
          let width = UInt32(exactly: (bounds.width * scale).rounded(.up)), width > 0,
          let height = UInt32(exactly: (bounds.height * scale).rounded(.up)), height > 0 else {
        return .failure(BitmapFailure(message: "session window has invalid screenshot geometry"))
    }
    let (pixelCount, overflow) = Int(width).multipliedReportingOverflow(by: Int(height))
    let (byteCount, byteOverflow) = pixelCount.multipliedReportingOverflow(by: 4)
    guard !overflow, !byteOverflow,
          let context = CGContext(data: nil, width: Int(width), height: Int(height),
                                  bitsPerComponent: 8, bytesPerRow: Int(width) * 4,
                                  space: CGColorSpaceCreateDeviceRGB(),
                                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue),
          let data = context.data else {
        return .failure(BitmapFailure(message: "session could not allocate screenshot bitmap"))
    }
    // UIKit coordinates grow downwards; bitmap-context device coordinates grow upwards.
    context.translateBy(x: 0, y: CGFloat(height))
    context.scaleBy(x: scale, y: -scale)
    context.translateBy(x: -bounds.origin.x, y: -bounds.origin.y)
    window.requireStillImages()
    context.nashiPicturesScreen = true
    window.setScreenPictureContents(true)
    window.layer.render(in: context)
    window.setScreenPictureContents(false)
    context.translateBy(x: bounds.origin.x - window.frame.origin.x, y: bounds.origin.y - window.frame.origin.y)
    drawKeyboard(in: context, over: window)
    NashiCostParts.measure(.statusBar) { drawSystemChrome(in: context, over: window) }
    nashiPaintCounts.report()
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
    return .success((width, height, rgba))
}

// Preserve floating-point JSON literals even when a component is a whole number.
private func number(_ value: Double) -> String {
    if value.isNaN { return "\"NaN\"" }
    if value.isInfinite { return value.sign == .minus ? "\"-Infinity\"" : "\"+Infinity\"" }
    return String(value)
}

private func numbers(_ values: [CGFloat]) -> String {
    "[" + values.map { number(Double($0)) }.joined(separator: ",") + "]"
}

private func rect(_ value: CGRect) -> String {
    numbers([value.origin.x, value.origin.y, value.size.width, value.size.height])
}

@MainActor
private func rgba(_ color: UIColor?) -> String {
    guard let color else { return "null" }
    var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
    guard color.getRed(&r, green: &g, blue: &b, alpha: &a) else { return "\"<unconvertible>\"" }
    return numbers([r, g, b, a])
}

private func jsonString(_ value: String?) throws -> String {
    String(decoding: try JSONEncoder().encode(value), as: UTF8.self)
}

@MainActor
private func snapshot(_ view: UIView, in window: UIWindow, forInput: Bool) throws -> String {
    let name: String
    if forInput {
        name = String(describing: type(of: view))
    } else if type(of: view) == UIView.self {
        name = "UIView"
    } else if type(of: view) == UIImageView.self {
        name = "UIImageView"
    } else if type(of: view) == UILabel.self {
        name = "UILabel"
    } else if type(of: view) == UITextField.self {
        name = "UITextField"
    } else if type(of: view) == UISwitch.self {
        name = "UISwitch"
    } else if type(of: view) == UISlider.self {
        name = "UISlider"
    } else if type(of: view) == UISegmentedControl.self {
        name = "UISegmentedControl"
    } else if type(of: view) == UIWindow.self {
        name = "UIWindow"
    } else {
        name = "<private>"
    }
    let layer = view.layer
    let t = layer.transform
    let bounds = rect(view.bounds)
    let transform = numbers([t.m11, t.m12, t.m13, t.m14, t.m21, t.m22, t.m23, t.m24,
                             t.m31, t.m32, t.m33, t.m34, t.m41, t.m42, t.m43, t.m44])
    let frame = rect(view.frame)
    let rootFrame = rect(view.convert(view.bounds, to: window))
    let alpha = number(Double(view.alpha))
    let classJSON = try jsonString(name)
    var inputFields = ""
    var textField = ""
    if forInput {
        let text = (view as? UILabel)?.text ?? (view as? UITextField)?.text
        if let text {
            inputFields = ",\"text\":" + (try jsonString(text))
        }
    } else if let label = view as? UILabel, label.includesTextInSessionSnapshot {
        textField = try "\"text\":{\"string\":\(jsonString(label.text)),\"pointSize\":\(number(Double(label.font.pointSize)))},"
    } else if name == "UITextField", let field = view as? UITextField, let font = field.font {
        textField = try "\"text\":{\"string\":\(jsonString(field.text)),\"pointSize\":\(number(Double(font.pointSize)))},"
    }
    var accessibilityFields = ""
    if view.isAccessibilityElement {
        let label = try jsonString(view.accessibilityLabel)
        let value = try jsonString(view.accessibilityValue)
        let frame = rect(view.accessibilityFrame)
        accessibilityFields = ",\"accessibility\":{\"label\":\(label),\"value\":\(value),\"traits\":\(view.accessibilityTraits.rawValue),\"frame\":\(frame)}"
    }
    if let elements = view.listedAccessibilityElements {
        let entries = try elements.map { element in
            let label = try jsonString(element.label)
            let value = try jsonString(element.value)
            return "{\"label\":\(label),\"value\":\(value),\"traits\":\(element.traits.rawValue),\"frame\":\(rect(element.frame))}"
        }
        accessibilityFields += ",\"accessibilityElements\":[\(entries.joined(separator: ","))]"
    } else if view.accessibilityElements != nil {
        // No recording holds the tree of a view whose list the app gave.
        nashiUnimplemented("UIView.accessibilityElements in the session's tree")
    }
    let node = """
        {"class":\(classJSON)\(inputFields)\(accessibilityFields),"frame":\(frame),"bounds":\(bounds),
        "rootFrame":\(rootFrame),"isHidden":\(view.isHidden),
        "alpha":\(alpha),"backgroundColor":\(rgba(view.backgroundColor)),
        "tintColor":\(rgba(view.tintColor)),\(textField)"layer":{"position":\(numbers([layer.position.x, layer.position.y])),
        "bounds":\(rect(layer.bounds)),"transform":\(transform),"cornerRadius":\(number(Double(layer.cornerRadius))),
        "opacity":\(number(Double(layer.opacity)))},"children":[
        """
    let children = try view.subviews.map { child in
        try snapshot(child, in: window, forInput: forInput)
    }
    return node + children.joined(separator: ",") + "]}"
}
