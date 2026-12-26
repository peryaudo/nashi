// SPDX-License-Identifier: Apache-2.0

// System symbol images and Label: docs/spec/SwiftUI/SymbolImages.md.

import Foundation
import UIKit
internal import NashiRuntime

// Give an opaque declaration a concrete result type while retaining its trap.
private func nashiUnimplemented<Result>(_ api: String, returning: Result.Type,
                                        file: String = #fileID, line: UInt = #line) -> Result {
    NashiRuntime.nashiUnimplemented(api, file: file, line: line)
}

/// What an image of a system symbol asks for; the icon and size follow from the environment.
@usableFromInline internal struct SystemSymbol: Equatable, Sendable {
    let name: String
    let variableValue: Double?
}

extension Image {
    public enum Scale: Sendable {
        case small
        case medium
        case large
    }

    public init(systemName: String) { self.init(symbol: SystemSymbol(name: systemName, variableValue: nil)) }
    public init(systemName: String, variableValue: Double?) {
        self.init(symbol: SystemSymbol(name: systemName, variableValue: variableValue))
    }
}

/// A label reads its title alone, so its symbol is no element.
private enum DecorativeSymbolKey: EnvironmentKey {
    static let defaultValue = false
}

/// The scale a view asks for; nil where none does, which is medium and in a navigation bar large.
private enum ImageScaleKey: EnvironmentKey {
    static let defaultValue: Image.Scale? = nil
}

extension EnvironmentValues {
    public var imageScale: Image.Scale {
        get { self[ImageScaleKey.self] ?? .medium }
        set { self[ImageScaleKey.self] = newValue }
    }
}

public extension View {
    nonisolated func imageScale(_ scale: Image.Scale) -> some View {
        environment(\.imageScale, scale)
    }
}

extension EnvironmentValues {
    fileprivate var symbolColor: UIColor {
        guard foregroundPaint == nil, let content = buttonContent else { return foregroundColor() }
        if isEnabled && content.keepsBarColors {
            // A bar's content takes a tint that is set, and otherwise the label color.
            guard let tint else { return barIconColor }
            return barColor(tint)
        }
        return content.color
    }

    /// A tint as a bar draws it: a system color, one that differs between the styles, is 10/255
    /// brighter in each channel in a dark bar (memo, "A symbol in a navigation bar item").
    private func barColor(_ tint: Color) -> UIColor {
        let color = tint.uiColor
        let styled = [UIUserInterfaceStyle.light, .dark].map {
            color.resolvedColor(with: UITraitCollection(userInterfaceStyle: $0))
        }
        guard colorScheme == .dark, styled[0] != styled[1] else { return resolved(color) }
        var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
        guard styled[1].getRed(&red, green: &green, blue: &blue, alpha: &alpha) else {
            nashiUnimplemented("View.tint(_:) of a color without components in a navigation bar")
        }
        func brighter(_ value: CGFloat) -> CGFloat { min(1, value + 10.0 / 255) }
        return UIColor(red: brighter(red), green: brighter(green), blue: brighter(blue), alpha: alpha)
    }
}

extension Image {
    /// A resizable symbol's natural size, which is not its plain size; zero for a name without a symbol.
    private nonisolated static func naturalSize(_ symbol: SystemSymbol, _ found: Bool, _ pointSize: CGFloat,
                                                _ weight: UIImage.SymbolWeight, _ scale: UIImage.SymbolScale) -> CGSize {
        guard found else { return .zero }
        guard let size = SymbolNaturalSize.of(symbol.name, pointSize: pointSize, weight: weight, scale: scale) else {
            nashiUnimplemented("Image.resizable() natural size of \(symbol.name)")
        }
        // A length that is not whole points lies a hair above its pixel: `sizeThatFits` of a hosting
        // controller rounds it up to the next one, a layout shows it as it is (UIKit/CommonSymbols memo).
        func held(_ length: CGFloat) -> CGFloat { length == length.rounded() ? length : length + 1e-9 }
        return CGSize(width: held(size.width), height: held(size.height))
    }

    @MainActor internal func symbolLayout(_ symbol: SystemSymbol, engine: ViewEngine,
                                          environment: EnvironmentValues) -> ViewLayout {
        // A symbol's own colors are not observed; as a template it takes the style as without a mode.
        if content.renderingMode == .some(.some(.original)) { nashiUnimplemented("Image.renderingMode(_:) of a symbol") }
        let font = environment.font ?? environment.buttonContent?.font ?? (environment[ListHeaderKey.self] ? .headline : .body)
        let styled = environment.textStyling.applied(to: font, weight: nil)
        var (pointSize, weight) = styled.symbolAttributes(environment.sizeCategory)
        let inBar = environment[BarItemKey.self]
        if inBar && environment.font == nil && environment.textStyling.bold != true && environment.textStyling.weight == nil {
            weight = .medium
        }
        let scale: UIImage.SymbolScale
        switch environment[ImageScaleKey.self] ?? (inBar ? .large : .medium) {
        case .small: scale = .small
        case .medium: scale = .medium
        case .large: scale = .large
        }
        let configuration = UIImage.SymbolConfiguration(pointSize: pointSize, weight: weight, scale: scale)
            .applying(UIImage.SymbolConfiguration(paletteColors: [environment.symbolColor]))
        // Nil for a name that Apple has no symbol of, which then takes no room.
        let found = UIImage(systemName: symbol.name, withConfiguration: configuration)
        let caps = caps, mode = mode
        // The frame leaves out the horizontal alignment insets, which the drawing overhangs.
        let insets = found?.alignmentRectInsets ?? .zero
        let plain = found.map { CGSize(width: $0.size.width - insets.left - insets.right, height: $0.size.height) } ?? .zero
        var layout = ViewLayout(isImage: true, count: 1, sizing: { offer in
            guard caps != nil else { return plain }
            func dimension(_ value: CGFloat, _ axis: KeyPath<CGSize, CGFloat>) -> CGFloat {
                guard value.isNaN || value == .greatestFiniteMagnitude else { return max(0, value) }
                return Self.naturalSize(symbol, found != nil, pointSize, weight, scale)[keyPath: axis]
            }
            return CGSize(width: dimension(offer.width, \.width), height: dimension(offer.height, \.height))
        }, zeroSpacingEdges: [.top, .bottom], draw: { rect, _ in
            guard var image = found, !rect.isEmpty else { return [:] }
            if !environment[DecorativeSymbolKey.self] { engine.accessibility.symbol(symbol.name, in: rect) }
            // Resized whole, the natural size's part in the middle of the image fills the frame.
            if let caps, mode == .stretch, caps == EdgeInsets() {
                let shown = Self.naturalSize(symbol, true, pointSize, weight, scale)
                let x = rect.width / shown.width, y = rect.height / shown.height
                // The canvas reaches a whole number of pixels past the frame, so that its edges stay on pixels.
                let screen = UIScreen.main.scale
                let left = (image.size.width - shown.width) / 2, top = (image.size.height - shown.height) / 2
                let past = CGSize(width: (max(left * x, 0) * screen).rounded(.up) / screen,
                                  height: (max(top * y, 0) * screen).rounded(.up) / screen)
                let area = rect.insetBy(dx: -past.width, dy: -past.height)
                let placed = CGAffineTransform(a: x, b: 0, c: 0, d: y, tx: past.width - left * x, ty: past.height - top * y)
                engine.drawImage(image.nashiSymbol(canvas: area.size, placed: placed), in: area)
                return [:]
            }
            if let caps {
                image = image.resizableImage(withCapInsets: UIEdgeInsets(top: caps.top, left: caps.leading, bottom: caps.bottom, right: caps.trailing),
                                             resizingMode: mode == .stretch ? .stretch : .tile)
            }
            let area = caps != nil ? rect : CGRect(x: rect.minX - insets.left, y: rect.minY,
                                                   width: rect.width + insets.left + insets.right, height: rect.height)
            engine.drawImage(image, in: area)
            return [:]
        })
        // Where a resizable symbol's baseline goes is not known. A name without a symbol has none.
        guard caps == nil else { return layout }
        let baseline = found.flatMap { image in image.baselineOffsetFromBottom.map { image.size.height - $0 } }
        layout.baselines = { _ in baseline.map { TextBaselines(first: $0, last: $0) } }
        return layout
    }
}

public nonisolated struct Label<Title, Icon>: View where Title : View, Icon : View {
    internal let title: Title
    internal let icon: Icon
    public nonisolated init(@ViewBuilder title: () -> Title, @ViewBuilder icon: () -> Icon) {
        self.init(title: title(), icon: icon())
    }
    internal init(title: Title, icon: Icon) { (self.title, self.icon) = (title, icon) }
    public var body: some View { return nashiUnimplemented("Label.body", returning: EmptyView.self) }
}

extension Label: InitialInputRefresh {
    var requiresInitialRefresh: Bool { true }
}

extension Label: LayoutView {
    /// The icon, 8 points, the title, on the title's first baseline. A list row gives the icon a
    /// column of 40 points and is as high as the title (memo, "Label").
    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        if let column = unavailableLayout(engine: engine, node: node, environment: environment, revision: revision) { return column }
        let inBar = environment[BarItemKey.self]
        let inList = !inBar && engine.isBuildingList && !environment[ListHeaderKey.self]
        var iconEnvironment = environment
        iconEnvironment[DecorativeSymbolKey.self] = true
        // The icon of a label in a light bar is a little short of black.
        if inBar && environment.foregroundPaint == nil && environment.tint == nil && environment.isEnabled
            && environment.colorScheme == .light && environment.buttonContent?.keepsBarColors != false {
            iconEnvironment.foregroundPaint = .color(Color(UIColor(white: 25.0 / 255, alpha: 1)))
        }
        if inList && environment.foregroundPaint == nil && environment.buttonContent == nil && environment.isEnabled {
            iconEnvironment.foregroundPaint = .color(environment.tint ?? Color(.systemBlue))
        }
        let icon = engine.build(self.icon, node: node.child(0), environment: iconEnvironment, revision: revision)
        if inBar { return icon }
        let title = engine.build(self.title, node: node.child(1), environment: environment, revision: revision)
        if inList, let hung = hangingIconLayout(icon: icon, title: title, environment: environment) { return hung }
        let rtl = environment.layoutDirection == .rightToLeft
        @MainActor func parts(_ offer: CGSize) -> (icon: CGSize, lead: CGFloat, title: CGSize, ascent: CGFloat, size: CGSize) {
            let iconSize = icon.size(CGSize(width: CGFloat.greatestFiniteMagnitude, height: .greatestFiniteMagnitude))
            let lead: CGFloat = inList ? 40 : iconSize.width + 8
            let titleWidth = offer.width.isNaN ? offer.width : max(0, offer.width - lead)
            let titleSize = title.size(CGSize(width: titleWidth, height: offer.height))
            let titleAscent = title.baselines?(titleSize)?.first ?? titleSize.height
            let iconAscent = icon.baselines?(iconSize)?.first ?? iconSize.height
            let ascent = inList ? titleAscent : max(titleAscent, iconAscent)
            let descent = inList ? titleSize.height - titleAscent
                : max(titleSize.height - titleAscent, iconSize.height - iconAscent)
            return (iconSize, lead, titleSize, ascent, CGSize(width: lead + titleSize.width, height: ascent + descent))
        }
        @MainActor func tops(_ offer: CGSize) -> (icon: CGFloat, title: CGFloat) {
            let (iconSize, _, titleSize, ascent, _) = parts(offer)
            return (ascent - (icon.baselines?(iconSize)?.first ?? iconSize.height),
                    ascent - (title.baselines?(titleSize)?.first ?? titleSize.height))
        }
        var layout = ViewLayout(count: 1, sizing: { parts($0).size }, textSpacing: title.textSpacing, draw: { rect, proposal in
            let (iconSize, lead, titleSize, _, _) = parts(rect.size)
            // In a list the icon is centered in the first 28 points of its column.
            let inset = inList ? (28 - iconSize.width) / 2 : 0
            let (iconTop, titleTop) = tops(rect.size)
            var preferences = icon.render(in: CGRect(x: rtl ? rect.maxX - inset - iconSize.width : rect.minX + inset,
                                                     y: rect.minY + iconTop, width: iconSize.width, height: iconSize.height))
            merge(&preferences, title.render(in: CGRect(x: rtl ? rect.maxX - lead - titleSize.width : rect.minX + lead,
                                                        y: rect.minY + titleTop, width: titleSize.width, height: titleSize.height),
                                             proposal: proposal))
            return preferences
        })
        guard icon.baselines != nil && title.baselines != nil else { return layout }
        layout.baselines = { size in
            let sizes = parts(size), places = tops(size)
            return TextBaselines.combined([icon.baselines?(sizes.icon)?.offset(by: places.icon),
                                           title.baselines?(sizes.title)?.offset(by: places.title)].compactMap { $0 })
        }
        return layout
    }
}

extension Label where Title == Text, Icon == Image {
    public nonisolated init(_ titleKey: LocalizedStringKey, systemImage name: String) {
        self.init(title: Text(titleKey), icon: Image(systemName: name))
    }
    @_disfavoredOverload public nonisolated init<S>(_ title: S, systemImage name: String) where S : StringProtocol {
        self.init(title: Text(title), icon: Image(systemName: name))
    }
    @_disfavoredOverload public nonisolated init(_ titleResource: LocalizedStringResource, systemImage name: String) {
        self.init(title: Text(resource: titleResource), icon: Image(systemName: name))
    }
    public nonisolated init(_ titleKey: LocalizedStringKey, image name: String) {
        nashiUnimplemented("Label.init(_:image:)")
    }
    @_disfavoredOverload public nonisolated init<S>(_ title: S, image name: String) where S : StringProtocol {
        nashiUnimplemented("Label.init(_:image:)")
    }
}
