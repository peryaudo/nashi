// SPDX-License-Identifier: Apache-2.0

// Turning the interface of the pinned device (docs/spec/NashiHost/Orientation.md).
import Foundation
import CoreGraphics
internal import NashiRuntime

public struct UIInterfaceOrientationMask: OptionSet, Sendable {
    public let rawValue: UInt
    public init(rawValue: UInt) { self.rawValue = rawValue }
    public static var portrait: Self { Self(rawValue: 1 << 1) }
    public static var portraitUpsideDown: Self { Self(rawValue: 1 << 2) }
    public static var landscapeRight: Self { Self(rawValue: 1 << 3) }
    public static var landscapeLeft: Self { Self(rawValue: 1 << 4) }
    public static var landscape: Self { [.landscapeLeft, .landscapeRight] }
    public static var all: Self { [.portrait, .portraitUpsideDown, .landscape] }
    public static var allButUpsideDown: Self { [.portrait, .landscape] }
}

extension UIInterfaceOrientationMask: _ObjectiveCBridgeable {
    public typealias _ObjectiveCType = NSNumber
    public func _bridgeToObjectiveC() -> NSNumber { NSNumber(value: rawValue) }
    public static func _forceBridgeFromObjectiveC(_ source: NSNumber, result: inout Self?) { result = Self(rawValue: source.uintValue) }
    public static func _conditionallyBridgeFromObjectiveC(_ source: NSNumber, result: inout Self?) -> Bool {
        result = Self(rawValue: source.uintValue)
        return true
    }
    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSNumber?) -> Self { Self(rawValue: source?.uintValue ?? 0) }
}

public enum UIInterfaceOrientation: Int, Sendable {
    case unknown = 0
    case portrait = 1
    case portraitUpsideDown = 2
    case landscapeRight = 3
    case landscapeLeft = 4

    internal var isLandscape: Bool { self == .landscapeRight || self == .landscapeLeft }
    internal var mask: UIInterfaceOrientationMask { .init(rawValue: 1 << UInt(rawValue)) }
}

/// What the interface of the one screen is turned to, and how it turns.
@MainActor
internal enum InterfaceGeometry {
    private(set) static var orientation = UIInterfaceOrientation.portrait
    // The latest orientation a device turn or a granted request asked for.
    private static var wanted = UIInterfaceOrientation.portrait

    static let portraitSize = CGSize(width: 402, height: 874)
    static var screenSize: CGSize { size(for: orientation) }
    private static func size(for orientation: UIInterfaceOrientation) -> CGSize {
        orientation.isLandscape ? CGSize(width: portraitSize.height, height: portraitSize.width) : portraitSize
    }

    /// What the system keeps from the edges of the screen.
    static var screenExclusion: UIEdgeInsets { exclusion(for: orientation) }
    private static func exclusion(for orientation: UIInterfaceOrientation) -> UIEdgeInsets {
        orientation.isLandscape ? UIEdgeInsets(top: 0, left: 62, bottom: 20, right: 62)
            : UIEdgeInsets(top: 62, left: 0, bottom: 34, right: 0)
    }
    static var indicatorExclusion: (top: CGFloat, bottom: CGFloat) {
        orientation.isLandscape ? (screenExclusion.top, screenExclusion.bottom) : (62, 62)
    }

    static func apply(_ traits: inout TraitValues) {
        if orientation.isLandscape { traits.verticalSizeClass = .compact }
    }

    /// The top of a navigation bar that the screen's own inset does not push down.
    static func navigationBarTop(safeTop: CGFloat) -> CGFloat {
        orientation.isLandscape && safeTop == 0 ? 24 : max(safeTop, 10)
    }

    // What a sheet over a compact height is told it turns to, though it fills the window.
    private static let compactSheetTransitionSize = CGSize(width: 414, height: 394)

    // A sheet from a presented controller starts 10 points lower (docs/spec/UIKit/ElevatedLevel.md).
    static func sheetFrame(in window: UIWindow, lowered: Bool) -> CGRect {
        var frame = window.bounds
        if orientation.isLandscape { return frame }
        let top = window.safeAreaInsets.top + (lowered ? 10 : 0)
        frame.origin.y += top
        frame.size.height -= top
        return frame
    }

    static func presentedSize(_ presented: UIViewController, for size: CGSize) -> CGSize {
        guard !presented.coversPresenter else { return size }
        return size.width > size.height ? compactSheetTransitionSize
            : CGSize(width: size.width, height: size.height - exclusion(for: .portrait).top)
    }

    // What the app's Info.plist lists for this iPhone; an app that lists none supports every orientation.
    private static var listedMask: UIInterfaceOrientationMask {
        let key = "UISupportedInterfaceOrientations"
        // The most specific variant first, in CoreFoundation's order (CFBundle_InfoPlist.c).
        let variants = ["-iphoneos~iphone", "~iphone", "-iphoneos", ""]
        let information = Bundle.main.infoDictionary ?? [:]
        guard let variant = variants.first(where: { information[key + $0] != nil }),
              let listed = information[key + variant] else { return .all }
        guard let names = listed as? [String] else { nashiUnimplemented(key) }
        let mask = names.reduce(into: UIInterfaceOrientationMask()) { mask, name in
            switch name {
            case "UIInterfaceOrientationPortrait": mask.insert(.portrait)
            case "UIInterfaceOrientationPortraitUpsideDown": mask.insert(.portraitUpsideDown)
            case "UIInterfaceOrientationLandscapeLeft": mask.insert(.landscapeLeft)
            case "UIInterfaceOrientationLandscapeRight": mask.insert(.landscapeRight)
            default: nashiUnimplemented(key)
            }
        }
        return mask.isEmpty ? .all : mask
    }

    static func applicationMask(for window: UIWindow?) -> UIInterfaceOrientationMask {
        let application = UIApplication.shared
        return application.delegate?.application?(application, supportedInterfaceOrientationsFor: window) ?? listedMask
    }

    // The root, or the topmost presented controller that fills the window.
    static func decidingController(of window: UIWindow) -> UIViewController? {
        var deciding = window.rootViewController
        var next = deciding?.presentedViewController
        while let presented = next {
            if presented.coversPresenter && !presented.isBeingDismissed { deciding = presented }
            next = presented.presentedViewController
        }
        return deciding
    }

    // What delegate and controller last answered. A geometry request goes by it without asking again.
    private static weak var askedWindow: UIWindow?
    private static weak var askedController: UIViewController?
    private static var askedMask: UIInterfaceOrientationMask = []

    private static func askSupportedMask(of window: UIWindow) -> UIInterfaceOrientationMask {
        let controller = decidingController(of: window)
        let mask = applicationMask(for: window).intersection(controller?.supportedInterfaceOrientations ?? .all)
        (askedWindow, askedController, askedMask) = (window, controller, mask)
        return mask
    }

    private static func lastSupportedMask(of window: UIWindow) -> UIInterfaceOrientationMask {
        askedWindow === window && askedController === decidingController(of: window) ? askedMask
            : askSupportedMask(of: window)
    }

    private static func choose(from allowed: UIInterfaceOrientationMask,
                               preferring: [UIInterfaceOrientation]) -> UIInterfaceOrientation? {
        let order = preferring + [.portrait, .landscapeRight, .landscapeLeft, .portraitUpsideDown]
        let chosen = order.first { allowed.contains($0.mask) }
        if chosen == .portraitUpsideDown { nashiUnimplemented("UIInterfaceOrientation.portraitUpsideDown") }
        return chosen
    }

    /// Turns the interface where what the key window supports asks for it.
    static func update() {
        guard let window = UIWindow.keyWindow, window.rootViewController != nil else { return }
        guard let target = choose(from: askSupportedMask(of: window), preferring: [wanted, orientation]) else {
            nashiUnimplemented("UIApplication.invalidInterfaceOrientationException")
        }
        turn(to: target)
    }

    static func setNeedsUpdate() {
        askedWindow = nil
        DispatchQueue.main.async { MainActor.assumeIsolated { update() } }
    }

    // A first root that has no view yet is loaded into an orientation it supports.
    static func window(_ window: UIWindow, willTake root: UIViewController?) {
        guard let root, UIWindow.keyWindow == nil || window.isKeyWindow else { return }
        // A root that another replaces is asked before it leaves.
        if window.isKeyWindow, window.rootViewController != nil { _ = askSupportedMask(of: window) }
        let allowed = applicationMask(for: window).intersection(root.supportedInterfaceOrientations)
        guard UIWindow.keyWindow == nil, !root.isViewLoaded,
              let target = choose(from: allowed, preferring: [wanted, orientation]), target != orientation else {
            setNeedsUpdate()
            return
        }
        let old = CGRect(origin: .zero, size: screenSize)
        orientation = target
        if window.frame == old { window.frame = CGRect(origin: .zero, size: screenSize) }
    }

    /// The device is held upright or on its side; the interface follows where that is supported.
    static func turnDevice(landscape: Bool) {
        wanted = landscape ? .landscapeRight : .portrait
        guard let window = UIWindow.keyWindow, window.rootViewController != nil,
              askSupportedMask(of: window).contains(wanted.mask) else { return }
        turn(to: wanted)
    }

    static func request(_ requested: UIInterfaceOrientationMask, in scene: UIWindowScene,
                        errorHandler: ((any Error) -> Void)?) {
        guard let window = scene.keyWindow ?? scene.windows.first else {
            nashiUnimplemented("UIWindowScene.requestGeometryUpdate(_:errorHandler:)")
        }
        let supported = lastSupportedMask(of: window)
        guard let target = choose(from: requested.intersection(supported), preferring: [orientation]) else {
            if let errorHandler { errorHandler(refusal(of: requested, supported: supported)) }
            return
        }
        wanted = target
        DispatchQueue.main.async { MainActor.assumeIsolated { turn(to: target) } }
    }

    private static func refusal(of requested: UIInterfaceOrientationMask,
                                supported: UIInterfaceOrientationMask) -> NSError {
        let description = "None of the requested orientations are supported by the view controller. "
            + "Requested: \(names(requested)); Supported: \(names(supported))"
        return NSError(domain: "UISceneErrorDomain", code: 101, userInfo: [NSLocalizedDescriptionKey: description])
    }

    // How the description orders portrait among landscapes, and names upside down, is not recorded.
    private static func names(_ mask: UIInterfaceOrientationMask) -> String {
        if mask == .portrait { return "portrait" }
        guard !mask.isEmpty, mask.isSubset(of: .landscape) else {
            nashiUnimplemented("UIWindowScene.requestGeometryUpdate(_:errorHandler:)")
        }
        let landscapes: [(UIInterfaceOrientationMask, String)] = [(.landscapeLeft, "landscapeLeft"),
                                                                  (.landscapeRight, "landscapeRight")]
        return landscapes.filter { mask.contains($0.0) }.map(\.1).joined(separator: ", ")
    }

    private static func turn(to target: UIInterfaceOrientation) {
        guard target != orientation else { return }
        let windows = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.flatMap(\.windows)
        let old = CGRect(origin: .zero, size: screenSize)
        let new = CGRect(origin: .zero, size: size(for: target))
        let coordinator = TransitionCoordinator()
        if old.size != new.size {
            for window in windows where window.frame == old {
                window.rootViewController?.viewWillTransition(to: new.size, with: coordinator)
            }
        }
        orientation = target
        if let key = UIWindow.keyWindow, key.rootViewController != nil { _ = askSupportedMask(of: key) }
        for window in windows {
            if window.frame == old { window.frame = new }
            window.refreshSafeArea()
            window.setNeedsLayout()
            window.layoutIfNeeded()
            resizePresentations(in: window, from: old.size)
            window.layoutIfNeeded()
        }
        coordinator.runAlongside()
        for window in windows { window.layoutIfNeeded() }
        DispatchQueue.main.async { MainActor.assumeIsolated { coordinator.runCompletions() } }
    }

    private static func resizePresentations(in window: UIWindow, from old: CGSize) {
        // A covered presenter is out of the window and waits for its dismissal.
        var controller = window.rootViewController
        while let current = controller {
            if let view = current.viewIfLoaded, view.superview == nil, view.frame.size == old {
                view.frame = window.bounds
            }
            controller = current.presentedViewController
        }
        for wrapper in window.subviews.compactMap({ $0 as? WindowPresentationView }) {
            guard wrapper.restsAsSheet else {
                wrapper.frame = window.bounds
                wrapper.subviews.first?.frame = wrapper.bounds
                continue
            }
            if let card = wrapper.subviews.first as? WindowPresentationView {
                wrapper.frame = window.bounds
                card.frame = sheetFrame(in: window, lowered: wrapper.isLowered)
                var container: UIView = card
                while let inner = container.subviews.first {
                    inner.frame = container.bounds
                    if inner.subviews.isEmpty || inner.enclosingController != nil { break }
                    container = inner
                }
            } else {
                wrapper.frame = sheetFrame(in: window, lowered: wrapper.isLowered)
                wrapper.subviews.first?.frame = wrapper.bounds
            }
            wrapper.refreshSafeArea()
        }
    }
}

@MainActor
public protocol UIViewControllerTransitionCoordinatorContext: NSObjectProtocol {}

@MainActor
public protocol UIViewControllerTransitionCoordinator: UIViewControllerTransitionCoordinatorContext {
    @discardableResult
    func animate(alongsideTransition animation: ((any UIViewControllerTransitionCoordinatorContext) -> Void)?,
                 completion: ((any UIViewControllerTransitionCoordinatorContext) -> Void)?) -> Bool
}

extension UIViewControllerTransitionCoordinator {
    @discardableResult
    public func animate(alongsideTransition animation: ((any UIViewControllerTransitionCoordinatorContext) -> Void)?) -> Bool {
        animate(alongsideTransition: animation, completion: nil)
    }
}

// A turn is not animated: the blocks run once the new geometry stands.
@MainActor
private final class TransitionCoordinator: NSObject, UIViewControllerTransitionCoordinator {
    private var alongside: [(any UIViewControllerTransitionCoordinatorContext) -> Void] = []
    private var completions: [(any UIViewControllerTransitionCoordinatorContext) -> Void] = []

    func animate(alongsideTransition animation: ((any UIViewControllerTransitionCoordinatorContext) -> Void)?,
                 completion: ((any UIViewControllerTransitionCoordinatorContext) -> Void)?) -> Bool {
        if let animation { alongside.append(animation) }
        if let completion { completions.append(completion) }
        return true
    }

    func runAlongside() {
        let blocks = alongside
        alongside = []
        for block in blocks { block(self) }
    }

    func runCompletions() {
        let blocks = completions
        completions = []
        for block in blocks { block(self) }
    }
}

extension UIViewController {
    // The default of viewWillTransition(to:with:): the children and what it presents hear it too.
    internal func forwardTransition(to size: CGSize, with coordinator: any UIViewControllerTransitionCoordinator) {
        for child in children { child.viewWillTransition(to: size, with: coordinator) }
        if let presented = presentedViewController, presented.presentingViewController === self {
            presented.viewWillTransition(to: InterfaceGeometry.presentedSize(presented, for: size), with: coordinator)
        }
    }

    public var traitCollection: UITraitCollection {
        if let view = viewIfLoaded {
            // A view's own written level does not reach its controller.
            let inherited: UIUserInterfaceLevel = view.isElevatedByPlace ? .elevated : .base
            let traits = view.traitCollection
            let level = traitOverrides.level ?? inherited
            if level == traits.userInterfaceLevel { return traits }
            var values = traits.values
            values.userInterfaceLevel = level
            return UITraitCollection(values: values)
        }
        var values = TraitValues.device
        if let level = traitOverrides.level { values.userInterfaceLevel = level }
        else if isPresentedElevated { values.userInterfaceLevel = .elevated }
        InterfaceGeometry.apply(&values)
        if overrideUserInterfaceStyle != .unspecified { values.userInterfaceStyle = overrideUserInterfaceStyle }
        return UITraitCollection(values: values)
    }

    internal var hidesStatusBar: Bool {
        childForStatusBarHidden?.hidesStatusBar ?? prefersStatusBarHidden
    }

    internal var hidesHomeIndicator: Bool {
        childForHomeIndicatorAutoHidden?.hidesHomeIndicator ?? prefersHomeIndicatorAutoHidden
    }
}

extension UIApplication {
    public func supportedInterfaceOrientations(for window: UIWindow?) -> UIInterfaceOrientationMask {
        InterfaceGeometry.applicationMask(for: window)
    }
}

@MainActor
@objc(UIStatusBarManager)
open class UIStatusBarManager: NSObject {
    private weak var scene: UIWindowScene?
    fileprivate init(scene: UIWindowScene) { self.scene = scene }

    // A compact height has no status bar.
    open var isStatusBarHidden: Bool {
        if InterfaceGeometry.orientation.isLandscape { return true }
        guard let window = scene?.keyWindow else { return false }
        return InterfaceGeometry.decidingController(of: window)?.hidesStatusBar ?? false
    }
}

extension UIWindowScene {
    @MainActor
    @objc(UIWindowSceneGeometry)
    open class Geometry: NSObject {
        open private(set) var interfaceOrientation: UIInterfaceOrientation
        fileprivate init(interfaceOrientation: UIInterfaceOrientation) { self.interfaceOrientation = interfaceOrientation }
    }

    @MainActor
    @objc(UIWindowSceneGeometryPreferences)
    open class GeometryPreferences: NSObject {
        fileprivate override init() {}

        @MainActor
        @objc(UIWindowSceneGeometryPreferencesIOS)
        open class iOS: GeometryPreferences {
            open var interfaceOrientations: UIInterfaceOrientationMask?
            public override init() { super.init() }
            public init(interfaceOrientations: UIInterfaceOrientationMask) {
                self.interfaceOrientations = interfaceOrientations
                super.init()
            }
        }
    }

    public var effectiveGeometry: Geometry { Geometry(interfaceOrientation: InterfaceGeometry.orientation) }
    public var statusBarManager: UIStatusBarManager? { UIStatusBarManager(scene: self) }

    public func requestGeometryUpdate(_ geometryPreferences: GeometryPreferences,
                                      errorHandler: ((any Error) -> Void)? = nil) {
        guard let preferences = geometryPreferences as? GeometryPreferences.iOS else {
            nashiUnimplemented("UIWindowScene.requestGeometryUpdate(_:errorHandler:)")
        }
        guard let requested = preferences.interfaceOrientations else { return }
        InterfaceGeometry.request(requested, in: self, errorHandler: errorHandler)
    }
}

/// Which of the parts the system draws over an app are shown.
@MainActor
internal func systemParts(over window: UIWindow) -> (statusBar: Bool, homeIndicator: Bool) {
    let deciding = InterfaceGeometry.decidingController(of: window)
    let statusBar = !(window.windowScene?.statusBarManager?.isStatusBarHidden ?? false)
    return (statusBar, !(deciding?.hidesHomeIndicator ?? false))
}

/// The device's own black cutout, which turns with the device.
@MainActor
internal func deviceCutout(in screen: CGRect) -> CGRect {
    // 376 by 110 pixels, 42 below the top, in the simulator's upright pictures.
    let length: CGFloat = 376 / 3, breadth: CGFloat = 110 / 3, inset: CGFloat = 14
    switch InterfaceGeometry.orientation {
    case .landscapeRight:
        return CGRect(x: screen.minX + inset, y: screen.midY - length / 2, width: breadth, height: length)
    case .landscapeLeft:
        return CGRect(x: screen.maxX - inset - breadth, y: screen.midY - length / 2, width: breadth, height: length)
    default:
        return CGRect(x: screen.midX - length / 2, y: screen.minY + inset, width: length, height: breadth)
    }
}

// The autoresizing masks whose result needs no rule of sharing: a flexible width or height takes
// the whole change of the superview's. A flexible margin is not implemented.
extension UIView {
    internal func assignAutoresizingMask(_ mask: UIView.AutoresizingMask) {
        guard mask.isSubset(of: [.flexibleWidth, .flexibleHeight]) else { nashiUnimplemented("UIView.autoresizingMask") }
        initialAutoresizingMask = mask
        assignedAutoresizingMask = mask
    }

    internal func autoresizeSubviews(from previous: CGSize) {
        let width = bounds.width - previous.width, height = bounds.height - previous.height
        for child in subviews where !child.assignedAutoresizingMask.isEmpty {
            let dx = child.assignedAutoresizingMask.contains(.flexibleWidth) ? width : 0
            let dy = child.assignedAutoresizingMask.contains(.flexibleHeight) ? height : 0
            let anchor = child.layer.anchorPoint
            child.bounds.size = CGSize(width: child.bounds.width + dx, height: child.bounds.height + dy)
            child.center = CGPoint(x: child.center.x + dx * anchor.x, y: child.center.y + dy * anchor.y)
        }
    }
}
