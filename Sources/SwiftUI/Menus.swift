// SPDX-License-Identifier: Apache-2.0

// docs/spec/SwiftUI/Menus.md.

import Foundation
import UIKit
internal import NashiRuntime

// UIKit's label draws its text only where its owner makes it to.
@_silgen_name("_NashiMakeDrawnLabel")
@MainActor private func nashiMakeDrawnLabel(_ frame: CGRect) -> UILabel

public nonisolated struct Menu<Label, Content>: View where Label : View, Content : View {
    internal let content: Content
    internal let label: Label
    internal let primaryAction: (() -> Void)?

    public nonisolated init(@ViewBuilder content: () -> Content, @ViewBuilder label: () -> Label) {
        (self.content, self.label, primaryAction) = (content(), label(), nil)
    }
    public nonisolated init(@ViewBuilder content: () -> Content, @ViewBuilder label: () -> Label, primaryAction: @escaping () -> Void) {
        (self.content, self.label, self.primaryAction) = (content(), label(), primaryAction)
    }
    public var body: some View { MenuLayoutView(menu: self) }
}

public extension Menu where Label == Text {
    nonisolated init(_ titleKey: LocalizedStringKey, @ViewBuilder content: () -> Content) {
        self.init(content: content, label: { Text(titleKey) })
    }
    @_disfavoredOverload nonisolated init<S>(_ title: S, @ViewBuilder content: () -> Content) where S : StringProtocol {
        self.init(content: content, label: { Text(title) })
    }
    @_disfavoredOverload nonisolated init(_ titleResource: LocalizedStringResource, @ViewBuilder content: () -> Content) {
        self.init(content: content, label: { Text(resource: titleResource) })
    }
    nonisolated init(_ titleKey: LocalizedStringKey, @ViewBuilder content: () -> Content, primaryAction: @escaping () -> Void) {
        self.init(content: content, label: { Text(titleKey) }, primaryAction: primaryAction)
    }
    @_disfavoredOverload nonisolated init<S>(_ title: S, @ViewBuilder content: () -> Content, primaryAction: @escaping () -> Void) where S : StringProtocol {
        self.init(content: content, label: { Text(title) }, primaryAction: primaryAction)
    }
    @_disfavoredOverload nonisolated init(_ titleResource: LocalizedStringResource, @ViewBuilder content: () -> Content, primaryAction: @escaping () -> Void) {
        self.init(content: content, label: { Text(resource: titleResource) }, primaryAction: primaryAction)
    }
}

public extension Menu where Label == SwiftUI.Label<Text, Image> {
    nonisolated init(_ titleKey: LocalizedStringKey, systemImage: String, @ViewBuilder content: () -> Content) {
        self.init(content: content, label: { SwiftUI.Label(titleKey, systemImage: systemImage) })
    }
    @_disfavoredOverload nonisolated init<S>(_ title: S, systemImage: String, @ViewBuilder content: () -> Content) where S : StringProtocol {
        self.init(content: content, label: { SwiftUI.Label(title, systemImage: systemImage) })
    }
    @_disfavoredOverload nonisolated init(_ titleResource: LocalizedStringResource, systemImage: String, @ViewBuilder content: () -> Content) {
        self.init(content: content, label: { SwiftUI.Label(titleResource, systemImage: systemImage) })
    }
    nonisolated init(_ titleKey: LocalizedStringKey, systemImage: String, @ViewBuilder content: () -> Content, primaryAction: @escaping () -> Void) {
        self.init(content: content, label: { SwiftUI.Label(titleKey, systemImage: systemImage) }, primaryAction: primaryAction)
    }
    @_disfavoredOverload nonisolated init(_ titleResource: LocalizedStringResource, systemImage: String, @ViewBuilder content: () -> Content, primaryAction: @escaping () -> Void) {
        self.init(content: content, label: { SwiftUI.Label(titleResource, systemImage: systemImage) }, primaryAction: primaryAction)
    }
}

public extension View {
    nonisolated func contextMenu<MenuItems>(@ViewBuilder menuItems: () -> MenuItems) -> some View where MenuItems : View {
        ContextMenuView(content: self, items: menuItems(), preview: EmptyView?.none)
    }
    nonisolated func contextMenu<M, P>(@ViewBuilder menuItems: () -> M, @ViewBuilder preview: () -> P) -> some View where M : View, P : View {
        ContextMenuView(content: self, items: menuItems(), preview: preview())
    }
}

// MARK: - The closed views

/// What opens a menu from one view, kept on the view's node. The content and the environment are
/// those of the last pass.
@MainActor private final class MenuSource {
    var content: any View = EmptyView()
    var preview: (any View)?
    var previewShape: (any Shape)?
    var environment = EnvironmentValues()
    weak var engine: ViewEngine?
    weak var node: ViewNode?
    var anchor = CGRect.zero
    var scrolls = false
    weak var overlay: MenuOverlay?

    func open(at rect: CGRect, isContextMenu: Bool) {
        guard overlay == nil, let engine, let node, let window = engine.host?.window else { return }
        var reader = MenuReader(engine: engine)
        var environment = environment
        environment.buttonContent = nil
        let entries = reader.entries(of: content, node: ViewNode(engine: engine), environment: environment)
        // A menu without an item is not presented (memo D11).
        guard !entries.isEmpty else { return }
        let overlay = MenuOverlay(window: window, environment: environment, reader: reader)
        self.overlay = overlay
        let source = engine.globalRect(rect)
        if isContextMenu {
            let lifted = preview.map { overlay.hosted($0, shape: previewShape, node: node, environment: environment) }
                ?? overlay.picture(of: source, shape: previewShape)
            overlay.present(entries, at: source, preview: lifted, keepsOrder: true)
        } else {
            overlay.present(entries, at: source, preview: nil, keepsOrder: scrolls)
        }
    }
}

private protocol MenuIconLabel {}
extension Label: MenuIconLabel {}

private nonisolated struct MenuLayoutView<Label: View, Content: View>: View, LayoutView {
    let menu: Menu<Label, Content>
    var body: Never { nashiUnimplemented("PrimitiveView.body") }

    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        let source = node.updateValue as? MenuSource ?? MenuSource()
        node.updateValue = source
        (source.content, source.environment, source.engine, source.node) = (menu.content, environment, engine, node)
        nonisolated(unsafe) let primary = menu.primaryAction
        let action: @MainActor () -> Void = {
            if let primary { primary() } else { source.open(at: source.anchor, isContextMenu: false) }
        }
        let button = engine.build(ButtonLayout(label: menu.label, role: nil, action: action),
                                  node: node.child(0), environment: environment, revision: revision)
        var result = button
        result.draw = { rect, proposal in
            let previous = engine.exposesNavigationMenuImage
            engine.exposesNavigationMenuImage = menu.label is any MenuIconLabel
                && engine.drawingView is NavigationToolbarHostingView
                && engine.drawingView?.superview is NavigationHostingBar
            defer { engine.exposesNavigationMenuImage = previous }
            let preferences = button.draw(rect, proposal)
            guard !HiddenLayout.active else { return preferences }
            source.anchor = rect
            source.scrolls = engine.drawsInScrollingContent
            if primary != nil && environment.isEnabled {
                engine.appendHoldRegion(node: node, layout: button, in: rect) {
                    source.open(at: rect, isContextMenu: false)
                }
            }
            return preferences
        }
        return result
    }
}

internal nonisolated struct ContextMenuView<Content: View, Items: View, Preview: View>: View, LayoutView {
    let content: Content
    let items: Items
    let preview: Preview?
    var body: Never { nashiUnimplemented("PrimitiveView.body") }

    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        let source = node.updateValue as? MenuSource ?? MenuSource()
        node.updateValue = source
        (source.content, source.environment, source.engine, source.node) = (items, environment, engine, node)
        source.preview = preview
        source.previewShape = ((preview.map { $0 as Any } ?? content) as? any MenuPreviewShaped)?.menuPreviewShape
        func wrap(_ layout: ViewLayout) -> ViewLayout {
            var result = layout
            result.members = layout.members?.map(wrap)
            result.draw = { rect, proposal in
                let preferences = layout.draw(rect, proposal)
                if environment.isEnabled && !HiddenLayout.active {
                    engine.appendHoldRegion(node: node, layout: layout, in: rect) {
                        source.open(at: rect, isContextMenu: true)
                    }
                }
                return preferences
            }
            return result
        }
        return wrap(engine.build(content, node: node.child(0), environment: environment, revision: revision))
    }
}

@MainActor private protocol MenuPreviewShaped { var menuPreviewShape: (any Shape)? { get } }
extension ContentShapeKindView: MenuPreviewShaped {
    var menuPreviewShape: (any Shape)? { kind.contains(.contextMenuPreview) ? shape : nil }
}

extension EnvironmentValues {
    /// A level such as `secondary` in the label of a button is a level of the button's color
    /// (SwiftUI/Menus `label_colors_under_foreground_style`).
    func levelledContentColor() -> UIColor {
        guard case let .level(level) = foregroundPaint, let color = buttonContent?.drawn else { return foregroundColor() }
        var environment = self
        environment.foregroundPaint = ForegroundPaint.color(Color(color)).atLevel(level)
        return environment.foregroundColor()
    }
}

// MARK: - The long press

private extension ViewEngine {
    /// Whether what is drawn now is content of a scroll view, a list's rows among it (memo D9).
    var drawsInScrollingContent: Bool {
        var view = drawingView ?? host
        while let current = view {
            if current is UIScrollView { return true }
            view = current.superview
        }
        return false
    }

    /// A region of no taps is one a long press opens a menu from. It is mapped and clipped as the
    /// regions of taps are.
    func appendHoldRegion(node: ViewNode, layout: ViewLayout, in rect: CGRect, _ open: @escaping () -> Void) {
        let area = layout.traits.area?(rect) ?? rect
        guard !area.isEmpty, !layout.traits.ignoresHits else { return }
        let masks = layout.hitShape.map { [HitMask(rect: area, path: $0(area), evenOdd: layout.hitEvenOdd)] } ?? []
        tapRegions.append(layout.traits.drawn(.init(node: ObjectIdentifier(node), rect: area, count: 0,
                                                    action: .gesture(open), masks: masks, press: nil), in: rect))
    }
}

/// The long press of one hosting view. It opens while the finger is still down, or, where the
/// clock did not get there, when a finger that stayed that long lifts.
@MainActor internal final class MenuHold {
    // The target's own choice (memo C1): half a second, and the 10 points a tap may stray.
    private static let duration: TimeInterval = 0.5
    private static let slop: CGFloat = 10

    private var region: ViewEngine.TapRegion?
    private var start = (point: CGPoint.zero, time: TimeInterval(0))
    private var timer: Timer?
    private var opened = false
    private var cancelPress: (() -> Void)?

    func began(_ touch: UITouch, at point: CGPoint, in engine: ViewEngine, cancelPress: @escaping () -> Void) {
        cancel()
        opened = false
        guard let region = engine.tapRegions.first(where: { $0.count == 0 && $0.contains(point) }) else { return }
        self.region = region
        self.cancelPress = cancelPress
        start = (point, touch.timestamp)
        timer = Timer.scheduledTimer(withTimeInterval: Self.duration, repeats: false) { [weak self] _ in
            MainActor.assumeIsolated { self?.open() }
        }
    }

    func moved(_ point: CGPoint) {
        if hypot(point.x - start.point.x, point.y - start.point.y) > Self.slop { cancel() }
    }

    /// Whether the touch has opened a menu, and so does nothing else.
    func ended(_ touch: UITouch) -> Bool {
        if touch.timestamp - start.time >= Self.duration { open() }
        cancel()
        defer { opened = false }
        return opened
    }

    func cancel() {
        timer?.invalidate()
        timer = nil
        region = nil
        cancelPress = nil
    }

    private func open() {
        guard let region else { return }
        let cancelPress = cancelPress
        cancel()
        opened = true
        cancelPress?()
        region.action.perform()
    }
}

// MARK: - The content of a menu

private struct MenuItem {
    var title: String
    var subtitle: String?
    var icon: UIImage?
    var isDestructive = false
    var isEnabled = true
    var action: @MainActor () -> Void = {}
    var submenu: [MenuEntry]?
}

private enum MenuEntry {
    case item(MenuItem)
    case header(String)
    case separator
}

@MainActor private protocol MenuButtonSource {
    var menuButton: (label: any View, role: ButtonRole?, action: @MainActor () -> Void) { get }
}
extension Button: MenuButtonSource {
    var menuButton: (label: any View, role: ButtonRole?, action: @MainActor () -> Void) { (label, role, action) }
}

@MainActor private protocol SubmenuSource {
    var submenu: (label: any View, content: any View, hasPrimaryAction: Bool) { get }
}
extension Menu: SubmenuSource {
    var submenu: (label: any View, content: any View, hasPrimaryAction: Bool) { (label, content, primaryAction != nil) }
}

@MainActor private protocol MenuSectionSource {
    var menuSection: (header: any View, content: any View, footer: Any?) { get }
}
extension Section: MenuSectionSource where Parent: View, Content: View {
    var menuSection: (header: any View, content: any View, footer: Any?) {
        (header, content, Footer.self == EmptyView.self ? nil : footer)
    }
}

@MainActor private protocol MenuLabelSource { var menuLabel: (title: any View, icon: any View) { get } }
extension SwiftUI.Label: MenuLabelSource { var menuLabel: (title: any View, icon: any View) { (title, icon) } }

/// A modifier that says something of the environment or the life of what is in it.
@MainActor private protocol MenuScope {
    func enter(_ environment: inout EnvironmentValues, _ reader: inout MenuReader) -> any View
}
extension EnvironmentValueView: MenuScope {
    @MainActor fileprivate func enter(_ environment: inout EnvironmentValues, _ reader: inout MenuReader) -> any View {
        environment[keyPath: keyPath] = value
        return content
    }
}
extension EnvironmentView: MenuScope {
    @MainActor fileprivate func enter(_ environment: inout EnvironmentValues, _ reader: inout MenuReader) -> any View {
        transform(&environment[keyPath: keyPath])
        return content
    }
}
extension AppearanceEffectView: MenuScope {
    @MainActor fileprivate func enter(_ environment: inout EnvironmentValues, _ reader: inout MenuReader) -> any View {
        guard case let .disabled(disabled) = effect else { nashiUnimplemented("a view effect on the content of a Menu") }
        environment.isEnabled = environment.isEnabled && !disabled
        return content
    }
}
extension AppearanceView: MenuScope {
    @MainActor fileprivate func enter(_ environment: inout EnvironmentValues, _ reader: inout MenuReader) -> any View {
        if let appear { reader.appears.append(appear) }
        if let disappear { reader.disappears.append(disappear) }
        return content
    }
}

/// Reads the items of a menu from its content: the views are asked, never drawn.
@MainActor private struct MenuReader {
    let engine: ViewEngine
    var appears: [() -> Void] = []
    var disappears: [() -> Void] = []

    mutating func entries(of view: any View, node: ViewNode, environment: EnvironmentValues) -> [MenuEntry] {
        var found: [MenuEntry] = []
        read(view, node: node, environment: environment, into: &found)
        // Separators stand only between items.
        var result: [MenuEntry] = []
        for entry in found {
            if case .separator = entry {
                if let last = result.last, case .separator = last { continue }
                if result.isEmpty { continue }
            }
            result.append(entry)
        }
        if let last = result.last, case .separator = last { result.removeLast() }
        return result
    }

    private mutating func read(_ view: any View, node: ViewNode, environment: EnvironmentValues,
                               into found: inout [MenuEntry]) {
        if view is EmptyView { return }
        if view is Divider { return found.append(.separator) }
        if let button = (view as? any MenuButtonSource)?.menuButton {
            let parts = parts(of: button.label, node: node.child(0), environment: environment)
            found.append(.item(MenuItem(title: parts.title, subtitle: parts.subtitle, icon: parts.icon,
                                        isDestructive: button.role == .destructive,
                                        isEnabled: environment.isEnabled, action: button.action)))
        } else if let menu = (view as? any SubmenuSource)?.submenu {
            if menu.hasPrimaryAction { nashiUnimplemented("Menu.init(content:label:primaryAction:) inside a menu") }
            let parts = parts(of: menu.label, node: node.child(0), environment: environment)
            let inner = entries(of: menu.content, node: node.child(1), environment: environment)
            found.append(.item(MenuItem(title: parts.title, subtitle: parts.subtitle, icon: parts.icon,
                                        isEnabled: environment.isEnabled, submenu: inner)))
        } else if let section = (view as? any MenuSectionSource)?.menuSection {
            if section.footer != nil { nashiUnimplemented("Section.init(content:footer:) inside a menu") }
            found.append(.separator)
            if !(section.header is EmptyView) {
                found.append(.header(parts(of: section.header, node: node.child(0), environment: environment).title))
            }
            read(section.content, node: node.child(1), environment: environment, into: &found)
            found.append(.separator)
        } else {
            descend(view, node: node, environment: environment) { reader, child, node, environment in
                reader.read(child, node: node, environment: environment, into: &found)
            }
        }
    }

    /// Goes into the containers, modifiers and custom views around the views of a menu or a label.
    private mutating func descend(_ view: any View, node: ViewNode, environment: EnvironmentValues,
                                  _ visit: (inout MenuReader, any View, ViewNode, EnvironmentValues) -> Void) {
        if let scope = view as? any MenuScope {
            var inner = environment
            let content = scope.enter(&inner, &self)
            visit(&self, content, node.child(0), inner)
        } else if let container = view as? any ContainerView {
            for child in EvaluationContext.evaluate(on: node, { container.children(in: node) }) {
                visit(&self, child.view, node.child(child.key), environment)
            }
        } else if view is Text || view is Color || view is any Shape || view is any LayoutView {
            nashiUnimplemented("\(type(of: view)) in a menu")
        } else {
            func body<V: View>(_ view: V) {
                engine.evaluateBody(view, node: node, environment: environment, revision: engine.nextRevision())
            }
            body(view)
            visit(&self, node.body!, node.child(0), environment)
        }
    }

    /// The title, subtitle and icon of a label (memo D6).
    private mutating func parts(of label: any View, node: ViewNode, environment: EnvironmentValues)
        -> (title: String, subtitle: String?, icon: UIImage?) {
        var texts: [String] = []
        var icon: UIImage?
        readLabel(label, node: node, environment: environment, texts: &texts, icon: &icon)
        guard texts.count <= 2 else { nashiUnimplemented("Menu.init(content:label:) with a label of more than two texts") }
        return (texts.first ?? "", texts.count > 1 ? texts[1] : nil, icon)
    }

    private mutating func readLabel(_ view: any View, node: ViewNode, environment: EnvironmentValues,
                                    texts: inout [String], icon: inout UIImage?) {
        if view is EmptyView { return }
        if let text = view as? Text {
            texts.append(text.resolvedContent(in: environment))
        } else if let image = view as? Image {
            if let symbol = image.symbol {
                let body = UIFont.preferredFont(forTextStyle: .body)
                icon = UIImage(systemName: symbol.name,
                               withConfiguration: UIImage.SymbolConfiguration(pointSize: body.pointSize))
            } else {
                icon = image.resolvedImage(in: environment)
            }
        } else if let label = (view as? any MenuLabelSource)?.menuLabel {
            readLabel(label.title, node: node.child(0), environment: environment, texts: &texts, icon: &icon)
            readLabel(label.icon, node: node.child(1), environment: environment, texts: &texts, icon: &icon)
        } else {
            descend(view, node: node, environment: environment) { reader, child, node, environment in
                reader.readLabel(child, node: node, environment: environment, texts: &texts, icon: &icon)
            }
        }
    }
}

// MARK: - The open menu

private enum MenuMetrics {
    // Recorded on iOS (Tests/MenuLookApp).
    static let width: CGFloat = 250
    static let maxHeight: CGFloat = 520
    static let cornerRadius: CGFloat = 34
    static let padding: CGFloat = 10
    static let rowHeight: CGFloat = 42
    static let textPadding: CGFloat = 32 / 3
    static let subtitleGap: CGFloat = 2 / 3
    static let headerHeight: CGFloat = 85 / 3
    static let separatorHeight: CGFloat = 21
    static let separatorInset: CGFloat = 24
    static let inset: CGFloat = 28
    static let iconColumn: CGFloat = 32
    static let iconCenter: CGFloat = 36
    static let chevronCenter: CGFloat = 31
    static let previewGap: CGFloat = 16
    static let dimming = UIColor(red: 22 / 255, green: 21 / 255, blue: 42 / 255, alpha: 0.21)
    static let shadowAlpha: CGFloat = 22 / 255
    static let shadowOffset: CGFloat = 8
    static let shadowBlur: CGFloat = 34
    static let shadowReach: CGFloat = 48
    static let plate = UIColor { UIColor(white: $0.userInterfaceStyle == .dark ? 15 / 255 : 250 / 255, alpha: 1) }
    static let separator = UIColor { UIColor(white: $0.userInterfaceStyle == .dark ? 1 : 0, alpha: 0.08) }
    /// The target's own choice: the least distance to the edge of the safe area.
    static let margin: CGFloat = 8
    /// The most a preview may take of the height, so that the menu keeps its place beside it.
    static let previewShare: CGFloat = 0.55
}

/// The open menu over everything of the window. A touch beside the menu closes it and reaches
/// nothing under it.
private final class MenuOverlay: UIView {
    private let reader: MenuReader
    private var plate: UIView?
    private var lifted: UIView?
    private var previewController: UIViewController?
    private var entries: [MenuEntry] = []
    private var source = CGRect.zero
    private var keepsOrder = true

    init(window: UIWindow, environment: EnvironmentValues, reader: MenuReader) {
        self.reader = reader
        super.init(frame: window.bounds)
        autoresizingMask = [.flexibleWidth, .flexibleHeight]
        overrideUserInterfaceStyle = environment.colorScheme == .dark ? .dark : .light
        window.addSubview(self)
    }
    required init?(coder: NSCoder) { nashiUnimplemented("Menu.init(content:label:) from a coder") }

    private var available: CGRect {
        bounds.inset(by: window?.safeAreaInsets ?? .zero).insetBy(dx: MenuMetrics.margin, dy: MenuMetrics.margin)
    }

    func present(_ entries: [MenuEntry], at source: CGRect, preview: UIView?, keepsOrder: Bool) {
        (self.entries, self.source, self.keepsOrder) = (entries, source, keepsOrder)
        if let preview {
            backgroundColor = MenuMetrics.dimming
            lifted = preview
            addSubview(preview)
        }
        show(entries)
        for appear in reader.appears { appear() }
    }

    /// The most room a preview takes, so that the menu keeps its own.
    private var previewLimit: CGSize {
        CGSize(width: available.width, height: available.height * MenuMetrics.previewShare)
    }

    /// A custom preview, hosted at the size of its content (memo D12). One with a shape of its own
    /// is a picture of it in that shape.
    func hosted(_ preview: any View, shape: (any Shape)?, node: ViewNode, environment: EnvironmentValues) -> UIView {
        let engine = ViewEngine()
        engine.inheritedEnvironment = environment.outsideTabContent
        let controller = UIHostingController(rootView: node.sheetContent { AnyView(preview) }, engine: engine)
        previewController = controller
        let limit = previewLimit
        var size = controller.sizeThatFits(in: limit)
        size = CGSize(width: min(max(1, size.width), limit.width), height: min(max(1, size.height), limit.height))
        let content: UIView = controller.view
        content.frame = CGRect(origin: .zero, size: size)
        if let shape {
            // Inside the safe area, which a hosting view would otherwise keep its content out of.
            content.frame.origin = available.origin
            addSubview(content)
            content.layoutIfNeeded()
            let outline = shape.path(in: content.bounds).cgPath(at: .zero)
            let image = UIGraphicsImageRenderer(size: size).image { context in
                context.cgContext.addPath(outline)
                context.cgContext.clip()
                _ = content.drawHierarchy(in: content.bounds, afterScreenUpdates: true)
            }
            content.removeFromSuperview()
            let view = UIImageView(image: image)
            view.frame = content.bounds
            return shadowed(view, outline: outline)
        }
        content.layer.cornerRadius = MenuMetrics.cornerRadius
        content.clipsToBounds = true
        content.isUserInteractionEnabled = false
        return shadowed(content, outline: CGPath(roundedRect: content.bounds, cornerWidth: MenuMetrics.cornerRadius,
                                                 cornerHeight: MenuMetrics.cornerRadius, transform: nil))
    }

    /// The view itself as it stands, in its preview shape (memo D13), made smaller where it would
    /// leave the menu no room.
    func picture(of rect: CGRect, shape: (any Shape)?) -> UIView {
        guard let window, rect.width >= 1, rect.height >= 1 else { return UIView() }
        let scale = min(1, previewLimit.width / rect.width, previewLimit.height / rect.height)
        let bounds = CGRect(x: 0, y: 0, width: rect.width * scale, height: rect.height * scale)
        let radius = min(MenuMetrics.cornerRadius, min(bounds.width, bounds.height) / 2)
        let outline = shape?.path(in: bounds).cgPath(at: .zero)
            ?? CGPath(roundedRect: bounds, cornerWidth: radius, cornerHeight: radius, transform: nil)
        // The overlay is not yet part of what is drawn.
        isHidden = true
        let image = UIGraphicsImageRenderer(size: bounds.size).image { context in
            context.cgContext.addPath(outline)
            context.cgContext.clip()
            context.cgContext.scaleBy(x: scale, y: scale)
            context.cgContext.translateBy(x: -rect.minX, y: -rect.minY)
            _ = window.drawHierarchy(in: window.bounds, afterScreenUpdates: true)
        }
        isHidden = false
        let view = UIImageView(image: image)
        view.frame = bounds
        return shadowed(view, outline: outline)
    }

    /// `content` over a soft shadow of `outline`.
    private func shadowed(_ content: UIView, outline: CGPath) -> UIView {
        let reach = MenuMetrics.shadowReach
        let size = CGSize(width: content.frame.width + 2 * reach, height: content.frame.height + 2 * reach)
        let view = MenuPanel(frame: content.frame)
        if let shadow = Self.shadow(of: outline, size: size) {
            let behind = UIImageView(image: shadow)
            behind.frame = CGRect(x: -reach, y: -reach, width: size.width, height: size.height)
            view.addSubview(behind)
        }
        content.frame = view.bounds
        view.addSubview(content)
        return view
    }

    /// The shadow is drawn in a bitmap of its own: the contexts of UIKit cast none here. It has one
    /// pixel to the point, since a blur that soft looks the same and takes a ninth of the time.
    private static func shadow(of outline: CGPath, size: CGSize) -> UIImage? {
        let width = Int(size.width.rounded(.up)), height = Int(size.height.rounded(.up))
        guard let cg = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
                                 space: CGColorSpaceCreateDeviceRGB(),
                                 bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
        cg.translateBy(x: 0, y: CGFloat(height))
        cg.scaleBy(x: 1, y: -1)
        cg.translateBy(x: MenuMetrics.shadowReach, y: MenuMetrics.shadowReach)
        // The shape itself is cut out, so that only the shadow is left around the content.
        cg.addRect(CGRect(origin: .zero, size: size).offsetBy(dx: -MenuMetrics.shadowReach, dy: -MenuMetrics.shadowReach))
        cg.addPath(outline)
        cg.clip(using: .evenOdd)
        // The fill is as faint as the shadow, so that nothing dark is left at the edge of the cut.
        cg.setShadow(offset: CGSize(width: 0, height: -MenuMetrics.shadowOffset), blur: MenuMetrics.shadowBlur,
                     color: UIColor.black.cgColor)
        cg.addPath(outline)
        cg.setFillColor(UIColor(white: 0, alpha: MenuMetrics.shadowAlpha).cgColor)
        cg.fillPath()
        return cg.makeImage().map { UIImage(cgImage: $0, scale: 1, orientation: .up) }
    }

    // MARK: The plate

    /// `entryTop` is where the row of an open submenu stood.
    private func show(_ entries: [MenuEntry], under title: MenuItem? = nil, entryTop: CGFloat? = nil) {
        plate?.removeFromSuperview()
        let area = available
        let width = min(MenuMetrics.width, area.width)
        // A source in the middle of the screen or below has its menu above it, and priority order then
        // keeps the first items closest to the source (memo D9).
        let above = lifted == nil && source.midY >= bounds.midY
        let rows = makeRows(above && !keepsOrder ? reversed(entries) : entries, under: title, width: width)
        let height = rows.reduce(2 * MenuMetrics.padding) { $0 + $1.frame.height }
        let most = min(height, MenuMetrics.maxHeight, area.height)
        var shown = most
        // The source is drawn to whole pixels, and the plate covers all of them.
        let scale = max(1, traitCollection.displayScale)
        var y: CGFloat
        if let lifted {
            let taken = lifted.frame.height + MenuMetrics.previewGap
            let top = max(area.minY, min(source.midY - lifted.frame.height / 2,
                                         area.maxY - taken - min(most, area.height - taken)))
            lifted.frame.origin = CGPoint(x: clamp(source.midX - lifted.frame.width / 2, lifted.frame.width, area.minX, area.maxX),
                                          y: top)
            y = top + taken
            shown = min(most, area.maxY - y)
        } else if above {
            let bottom = min((source.maxY * scale - 0.01).rounded(.up) / scale, area.maxY)
            shown = min(most, bottom - area.minY)
            y = bottom - shown
        } else {
            y = max((source.minY * scale + 0.01).rounded(.down) / scale, area.minY)
            shown = min(most, area.maxY - y)
        }
        if let entryTop {
            shown = most
            y = clamp(entryTop - MenuMetrics.padding, shown, area.minY, area.maxY)
        }
        shown = max(0, shown)
        // Centered on the source, or in line with its side where that would leave the screen.
        var x = source.midX - width / 2
        if x < area.minX { x = source.minX } else if x + width > area.maxX { x = source.maxX - width }
        x = clamp(x, width, area.minX, area.maxX)

        let radius = min(MenuMetrics.cornerRadius, shown / 2)
        let scroll = UIScrollView(frame: CGRect(x: 0, y: 0, width: width, height: shown))
        scroll.backgroundColor = MenuMetrics.plate
        scroll.layer.cornerRadius = radius
        scroll.clipsToBounds = true
        scroll.contentSize = CGSize(width: width, height: height)
        var offset = MenuMetrics.padding
        for row in rows {
            row.frame.origin.y = offset
            offset += row.frame.height
            scroll.addSubview(row)
        }
        scroll.frame.origin = CGPoint(x: x, y: y)
        let panel = shadowed(scroll, outline: CGPath(roundedRect: CGRect(x: 0, y: 0, width: width, height: shown),
                                                     cornerWidth: radius, cornerHeight: radius, transform: nil))
        plate = panel
        addSubview(panel)
    }

    private func clamp(_ start: CGFloat, _ length: CGFloat, _ low: CGFloat, _ high: CGFloat) -> CGFloat {
        max(low, min(start, high - length))
    }

    /// The groups between separators from the last to the first, and each from its last item,
    /// under its header.
    private func reversed(_ entries: [MenuEntry]) -> [MenuEntry] {
        var groups: [[MenuEntry]] = [[]]
        for entry in entries {
            if case .separator = entry { groups.append([]) } else { groups[groups.count - 1].append(entry) }
        }
        let turned = groups.reversed().map { group -> [MenuEntry] in
            let headers = group.filter { if case .header = $0 { true } else { false } }
            return headers + group.filter { if case .header = $0 { false } else { true } }.reversed()
        }
        return Array(turned.joined(separator: [.separator]))
    }

    private func makeRows(_ entries: [MenuEntry], under title: MenuItem?, width: CGFloat) -> [UIView] {
        var rows: [UIView] = []
        if let title {
            // The submenu's own entry heads its items, and leads back.
            var head = title
            (head.icon, head.subtitle, head.submenu) = (nil, nil, nil)
            rows.append(row(head, iconColumn: false, isHead: true, width: width) { [weak self] _ in
                guard let self else { return }
                self.show(self.entries)
            })
            rows.append(separator(width: width))
        }
        // An icon moves in the items of its group alone.
        for (index, group) in entries.split(omittingEmptySubsequences: false, whereSeparator: {
            if case .separator = $0 { true } else { false }
        }).enumerated() {
            if index > 0 { rows.append(separator(width: width)) }
            let hasIcons = group.contains { if case .item(let item) = $0 { item.icon != nil } else { false } }
            for entry in group {
                switch entry {
                case .separator:
                    break
                case .header(let text):
                    let label = nashiMakeDrawnLabel(CGRect(x: MenuMetrics.inset, y: 2,
                                                           width: width - 2 * MenuMetrics.inset, height: 47 / 3))
                    label.text = text
                    label.font = .preferredFont(forTextStyle: .footnote)
                    label.textColor = .secondaryLabel
                    let view = MenuPanel(frame: CGRect(x: 0, y: 0, width: width, height: MenuMetrics.headerHeight))
                    view.addSubview(label)
                    rows.append(view)
                case .item(let item):
                    rows.append(row(item, iconColumn: hasIcons, isHead: false, width: width) { [weak self] row in
                        guard let self else { return }
                        if let inner = item.submenu {
                            return self.show(inner, under: item, entryTop: row.convert(row.bounds, to: self).minY)
                        }
                        // The menu is gone before the app's code runs (memo D8).
                        self.close()
                        item.action()
                    })
                }
            }
        }
        return rows
    }

    private func separator(width: CGFloat) -> UIView {
        let view = MenuPanel(frame: CGRect(x: 0, y: 0, width: width, height: MenuMetrics.separatorHeight))
        let line = UIView(frame: CGRect(x: MenuMetrics.separatorInset, y: MenuMetrics.padding,
                                        width: width - 2 * MenuMetrics.separatorInset, height: 1))
        line.backgroundColor = MenuMetrics.separator
        view.addSubview(line)
        return view
    }

    private func row(_ item: MenuItem, iconColumn: Bool, isHead: Bool, width: CGFloat,
                     action: @escaping @MainActor (UIView) -> Void) -> UIView {
        let row = MenuRow(frame: .zero)
        let color: UIColor = !item.isEnabled ? .tertiaryLabel : item.isDestructive ? .systemRed : .label
        let leading = MenuMetrics.inset + (iconColumn ? MenuMetrics.iconColumn : 0)
        let trailing = MenuMetrics.inset + (item.submenu == nil && !isHead ? 0 : 20)
        let textWidth = width - leading - trailing
        var labels: [UILabel] = []
        for (text, style, textColor) in [(item.title, isHead ? UIFont.TextStyle.headline : .body, color),
                                         (item.subtitle, .footnote, item.isEnabled ? .secondaryLabel : color)] {
            guard let text else { continue }
            let label = nashiMakeDrawnLabel(.zero)
            label.text = text
            label.font = .preferredFont(forTextStyle: style)
            label.textColor = textColor
            label.isAccessibilityElement = false
            let size = label.sizeThatFits(CGSize(width: textWidth, height: .greatestFiniteMagnitude))
            label.frame = CGRect(x: leading, y: 0, width: textWidth, height: size.height)
            labels.append(label)
        }
        let textHeight = labels.reduce(0) { $0 + $1.frame.height } + CGFloat(max(0, labels.count - 1)) * MenuMetrics.subtitleGap
        let height = max(MenuMetrics.rowHeight, textHeight + 2 * MenuMetrics.textPadding)
        row.frame = CGRect(x: 0, y: 0, width: width, height: height)
        var y = (height - textHeight) / 2
        for label in labels {
            label.frame.origin.y = y
            y += label.frame.height + MenuMetrics.subtitleGap
            row.addSubview(label)
        }
        func mark(_ image: UIImage, centerX: CGFloat) {
            let scale = min(1, 24 / max(image.size.width, image.size.height, 1))
            let size = CGSize(width: image.size.width * scale, height: image.size.height * scale)
            let view = UIImageView(image: image.renderingMode == .alwaysOriginal
                                   ? image : image.withTintColor(color, renderingMode: .alwaysOriginal))
            view.frame = CGRect(x: centerX - size.width / 2, y: (height - size.height) / 2,
                                width: size.width, height: size.height)
            row.addSubview(view)
        }
        if let icon = item.icon { mark(icon, centerX: MenuMetrics.iconCenter) }
        if item.submenu != nil || isHead,
           let chevron = UIImage(systemName: isHead ? "chevron.down" : "chevron.right",
                                 withConfiguration: UIImage.SymbolConfiguration(pointSize: 13)) {
            mark(chevron, centerX: width - MenuMetrics.chevronCenter)
        }
        row.isAccessibilityElement = true
        row.accessibilityLabel = item.title
        row.accessibilityTraits = item.isEnabled ? .button : [.button, .notEnabled]
        row.action = item.isEnabled ? action : nil
        return row
    }

    func close() {
        removeFromSuperview()
        for disappear in reader.disappears { disappear() }
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard touches.first?.view === self else { return }
        close()
    }
}

/// A part of the menu that is not an item: a touch on it does nothing.
private final class MenuPanel: UIView {
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {}
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {}
}

private final class MenuRow: UIView {
    var action: (@MainActor (UIView) -> Void)?

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        if action != nil { backgroundColor = .systemFill }
    }
    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) { backgroundColor = nil }
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        backgroundColor = nil
        guard let touch = touches.first, bounds.contains(touch.location(in: self)) else { return }
        action?(self)
    }
}
