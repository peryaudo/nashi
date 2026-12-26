// SPDX-License-Identifier: Apache-2.0

// The tab bar's look (ADR-0301), placed as docs/spec/SwiftUI/TabView.md states.

import Foundation
import UIKit
import CoreGraphics
internal import NashiRuntime

/// What one item of the bar shows.
@MainActor internal struct TabBarItem {
    let title: String?
    let picture: UIImage?
    let symbol: String?
    let badge: String?

    init(_ entry: TabEntry, environment: EnvironmentValues) {
        let title = entry.title?.resolvedContent(in: environment)
        self.title = title?.isEmpty == false ? title : nil
        let badge = entry.badge?.resolvedContent(in: environment)
        self.badge = badge?.isEmpty == false ? badge : nil
        switch entry.image {
        case .picture(let image): (picture, symbol) = (image, nil)
        case .named(let name): (picture, symbol) = (UIImage(named: name), nil)
        case .symbol(let name): (picture, symbol) = (nil, SymbolBox.absent.contains(name) ? nil : name)
        case nil: (picture, symbol) = (nil, nil)
        }
    }

    var hasImage: Bool { picture != nil || symbol != nil }
    var imageSize: CGSize { symbol.map { SymbolBox($0).size } ?? picture?.size ?? .zero }
}

// Internal Swift ABI entry point defined in UIKit/UILabel.swift.
@_silgen_name("_NashiMakeDrawnLabel")
@MainActor private func nashiMakeDrawnLabel(_ frame: CGRect) -> UILabel

/// The box a symbol's image view takes in the bar (memo, "The bar's geometry").
private struct SymbolBox {
    let size: CGSize
    // Below the bar's top.
    let top: CGFloat

    // The recorded widths and heights, in thirds of a point.
    private static let thirds: [String: (width: Int, height: Int)] = [
        "star": (91, 85), "star.fill": (91, 85), "gear": (87, 87), "house": (100, 84),
        "house.fill": (100, 84), "bell": (79, 84), "bell.fill": (79, 84), "person": (76, 74),
        "person.fill": (76, 74), "heart": (86, 75), "heart.fill": (86, 75), "magnifyingglass": (83, 80),
        "bookmark": (73, 86), "bookmark.fill": (73, 86), "folder": (96, 75), "folder.fill": (96, 75),
        "clock": (82, 82), "clock.fill": (82, 82), "map": (89, 79), "map.fill": (89, 79),
        "cart": (95, 80), "cart.fill": (95, 80), "calendar": (87, 75), "envelope": (101, 71),
        "envelope.fill": (101, 71), "message": (92, 78), "message.fill": (92, 78), "list.bullet": (88, 63),
        "photo": (99, 75), "photo.fill": (99, 75), "camera": (102, 77), "camera.fill": (102, 77),
        "doc": (76, 86), "doc.fill": (76, 86), "tray": (99, 71), "tray.fill": (99, 71),
        "plus.circle": (82, 82), "plus.circle.fill": (82, 82), "trash": (77, 89), "trash.fill": (77, 89),
        "paperplane": (86, 84), "paperplane.fill": (86, 84), "flag": (79, 79), "flag.fill": (79, 79),
    ]
    // Names the oracle shows no image for.
    static let absent: Set<String> = ["gear.fill", "magnifyingglass.fill", "calendar.fill", "list.bullet.fill"]

    // An unrecorded symbol takes a square of 29 points, a choice of the target's look.
    init(_ name: String) {
        let found = Self.thirds[name] ?? (width: 87, height: 87)
        size = CGSize(width: CGFloat(found.width) / 3, height: CGFloat(found.height) / 3)
        // The middle stands 24 points below the bar's top, but for these.
        let middle: CGFloat = switch name {
        case "star", "star.fill": 139.0 / 6
        case "gear": 143.0 / 6
        default: 24
        }
        top = middle - size.height / 2
    }
}

@MainActor private final class TabBarItemView: UIView {
    var activate: (() -> Void)?
    override func accessibilityActivate() -> Bool {
        guard let activate else { return false }
        activate()
        return true
    }
}

@MainActor private final class TabBarController: UIViewController {
    override func loadView() { view = UIView(frame: .zero) }
}

/// The bar of one mounted tab view, a child of the hosting controller.
@MainActor internal final class TabBarMount {
    /// How far above the bottom of the safe area the content ends.
    static let contentInset: CGFloat = 49
    private static let titleFont = UIFont.systemFont(ofSize: 10, weight: .medium)
    private static let height: CGFloat = 62
    private let controller = TabBarController(nibName: nil, bundle: nil)

    /// Memo, "The bar's geometry": where the items' middles stand from the screen's, by their number.
    private static func centers(_ count: Int) -> [CGFloat] {
        switch count {
        case 1: [0]
        case 2: [-43, 43]
        case 3: [-257.0 / 3, 0, 257.0 / 3]
        case 4: [-761.0 / 6, -253.0 / 6, 257.0 / 6, 761.0 / 6]
        case 5: [-827.0 / 6, -68.75, 1.0 / 6, 821.0 / 12, 826.0 / 6]
        default: []
        }
    }

    // All items alike while they fit; else one that needs more than `base` keeps its need and the
    // others share the rest (memo, "The bar's geometry").
    private static func widths(_ needs: [CGFloat], beyond base: CGFloat, within room: CGFloat) -> [CGFloat] {
        let count = CGFloat(needs.count)
        let widest = needs.max() ?? 0
        if widest * count <= room { return needs.map { _ in widest } }
        let wide = needs.filter { $0 > base }
        let share = (room - wide.reduce(0, +)) / (count - CGFloat(wide.count))
        // An item no wider than its margins holds nothing.
        guard wide.count < needs.count, share > 32 else { return needs.map { _ in room / count } }
        return needs.map { $0 > base ? $0 : share }
    }

    func remove() {
        controller.willMove(toParent: nil)
        controller.viewIfLoaded?.removeFromSuperview()
        controller.removeFromParent()
    }

    /// Draws the bar with its top at `top`, and returns each item's rectangle in the window.
    func show(_ items: [TabBarItem], selected: Int, top: CGFloat, in rect: CGRect, engine: ViewEngine,
              environment: EnvironmentValues, actions: [@MainActor () -> Void]) -> [CGRect] {
        guard let host = engine.host else { return [] }
        let count = CGFloat(items.count)
        var centers = Self.centers(items.count)
        let width: CGFloat = switch items.count {
        case 3: 257.0 / 3
        case 4: 84.75
        case 5: 68.75
        default: 86
        }
        let needs = items.map { max(width, $0.imageSize.width + 32, titleWidth($0.title) + 32) }
        let room = rect.width - 58
        var widths = items.map { _ in width }
        if centers.count != items.count || needs.contains(where: { $0 > width }) || width * count > room {
            widths = Self.widths(needs, beyond: width, within: max(0, room))
            var left = -widths.reduce(0, +) / 2
            centers = widths.map { width in
                defer { left += width }
                return left + width / 2
            }
        }
        let barLeft = rect.midX + (centers.first ?? 0) - (widths.first ?? 0) / 2 - 8
        let barRight = rect.midX + (centers.last ?? 0) + (widths.last ?? 0) / 2 + 8
        let bar = CGRect(x: barLeft, y: top, width: barRight - barLeft, height: Self.height)
        let attaching = engine.controller != nil && controller.parent !== engine.controller
        if attaching { engine.controller?.addChild(controller) }
        let view: UIView = controller.view
        let destination = engine.drawingView ?? host
        if view.superview !== destination { destination.addSubview(view) }
        destination.bringSubviewToFront(view)
        if attaching { controller.didMove(toParent: engine.controller) }
        view.frame = destination.convert(bar, from: host.window)
        view.isUserInteractionEnabled = false
        engine.coveringBars.append(view)
        for subview in view.subviews { subview.removeFromSuperview() }
        guard count > 0 else { return [] }

        let dark = environment.colorScheme == .dark
        // The fill, shadow and rim of the shapes of a navigation bar; no glass (ADR-0301).
        let groundFill = dark ? UIColor(white: 25.0 / 255, alpha: 1)
            : UIColor(red: 251 / 255, green: 251 / 255, blue: 1, alpha: 1)
        let ground = plate(CGRect(origin: .zero, size: bar.size), color: groundFill)
        nashiSetLayerMaterialEdge(ground.layer)
        view.addSubview(ground)
        let frames = zip(centers, widths).map { CGRect(x: rect.midX + $0 - $1 / 2, y: top, width: $1, height: Self.height) }
        let scale = UIScreen.main.scale
        // The other items take neither the tint nor the label color (memo, "Under a tint").
        let plain = UIColor(white: (dark ? 243 : 25) / 255, alpha: 1)
        // The unselected layer, then the tinted copy seen through the selected item's plate.
        for (index, item) in items.enumerated() {
            let itemView = TabBarItemView(frame: frames[index].offsetBy(dx: -bar.minX, dy: -bar.minY))
            view.addSubview(itemView)
            fill(itemView, with: item, center: widths[index] / 2, origin: frames[index].minX, color: plain,
                 environment: environment, scale: scale)
            if environment.servesAccessibilityClient {
                // The item is the element; what it shows is not listed again.
                for label in itemView.subviews { label.isAccessibilityElement = false }
                itemView.isAccessibilityElement = true
                itemView.accessibilityLabel = item.title ?? ""
                itemView.accessibilityValue = item.badge
                itemView.accessibilityTraits = index == selected ? [.button, .selected] : .button
                itemView.activate = actions[index]
            }
        }
        if items.indices.contains(selected) {
            // Whole points, and bounds that keep the bar's coordinates: both layers then have the same frames.
            let shown = frames[selected].offsetBy(dx: -bar.minX, dy: -bar.minY).insetBy(dx: 0, dy: 4).integral
            let lens = plate(shown, color: UIColor(white: dark ? 0.3 : 0.86, alpha: 1))
            lens.bounds.origin = shown.origin
            lens.clipsToBounds = true
            view.addSubview(lens)
            for (index, item) in items.enumerated() {
                let copy = UIView(frame: frames[index].offsetBy(dx: -bar.minX, dy: -bar.minY))
                lens.addSubview(copy)
                fill(copy, with: item, center: widths[index] / 2, origin: frames[index].minX,
                     color: selectedColor(environment),
                     environment: environment, scale: scale)
                for label in copy.subviews { label.isAccessibilityElement = false }
            }
        }
        for (index, item) in items.enumerated() {
            guard let text = item.badge else { continue }
            let badge = label(text, font: .systemFont(ofSize: 13), color: .white)
            let written = (textWidth(badge) * scale).rounded(.up) / scale
            let badgeWidth = max(55.0 / 3, written + 8)
            // A badge overlaps its image's trailing edge; over a title alone it starts 4 points before the middle.
            let lead = item.hasImage ? item.imageSize.width / 2 - 14.0 / 3 : -4
            let scaled = (frames[index].midX + lead) * scale
            let left = (scaled + 0.001).rounded(.down) / scale
            let pill = plate(CGRect(x: left - bar.minX, y: 6, width: badgeWidth, height: 55.0 / 3), color: .systemRed)
            badge.frame = CGRect(x: (badgeWidth - written) / 2, y: 0, width: written, height: pill.bounds.height)
            badge.isAccessibilityElement = false
            pill.addSubview(badge)
            view.addSubview(pill)
        }
        return frames
    }

    /// The tint, or the accent color, as the bar shows it: darker in the light style and lighter in
    /// the dark one (memo, "Under a tint").
    private func selectedColor(_ environment: EnvironmentValues) -> UIColor {
        let tint = environment.tintColor ?? environment.resolved(.systemBlue)
        var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
        guard tint.getRed(&red, green: &green, blue: &blue, alpha: &alpha) else {
            nashiUnimplemented("View.tint(_:) of a color without components in a tab bar")
        }
        let shift: CGFloat = (environment.colorScheme == .dark ? 26.7 : -10) / 255
        func shown(_ part: CGFloat) -> CGFloat { min(max(part + shift, 0), 1) }
        return UIColor(red: shown(red), green: shown(green), blue: shown(blue), alpha: alpha)
    }

    private func plate(_ frame: CGRect, color: UIColor) -> UIView {
        let view = UIView(frame: frame)
        view.backgroundColor = color
        view.layer.cornerRadius = frame.height / 2
        return view
    }

    private func label(_ text: String, font: UIFont, color: UIColor) -> UILabel {
        let label = nashiMakeDrawnLabel(.zero)
        label.text = text
        label.font = font
        label.textColor = color
        return label
    }

    private func titleWidth(_ title: String?) -> CGFloat {
        title.map { textWidth(label($0, font: Self.titleFont, color: .label)) } ?? 0
    }

    private func textWidth(_ label: UILabel) -> CGFloat {
        guard let text = label.text, let font = label.font else { return 0 }
        return (text as NSString).size(withAttributes: [.font: font]).width
    }

    // `origin` is the item's left edge in the window, on whose pixels and points images rest.
    private func fill(_ parent: UIView, with item: TabBarItem, center: CGFloat, origin: CGFloat, color: UIColor,
                      environment: EnvironmentValues, scale: CGFloat) {
        func pixel(_ value: CGFloat) -> CGFloat { (value * scale).rounded() / scale }
        let traits = environment.colorTraits
        let resolved = color.resolvedColor(with: traits)
        if let name = item.symbol {
            let box = SymbolBox(name)
            // The bar takes the filled form where the set has one (memo D8). Where the symbol has no
            // recorded box, the icon takes a square of 22 points, a choice of the target's look.
            func drawn(_ name: String) -> UIImage? {
                let ink = CGRect(x: (box.size.width - 22) / 2, y: (box.size.height - 22) / 2, width: 22, height: 22)
                return SystemIcon.mark(named: name, pointSize: 17, weight: .regular, scale: .medium, size: box.size,
                                       color: resolved.cgColor, screenScale: scale)
                    ?? SystemIcon.image(named: name, weight: .regular, size: box.size, fitting: ink,
                                        color: resolved.cgColor, scale: scale)
            }
            guard let image = drawn(name + ".fill") ?? drawn(name) else {
                nashiUnimplemented("Tab.init(_:systemImage:content:)")
            }
            let view = UIImageView(image: image)
            view.frame = CGRect(x: pixel(origin + center - box.size.width / 2) - origin,
                                y: item.title == nil ? box.top + 7 : box.top, width: box.size.width, height: box.size.height)
            parent.addSubview(view)
        } else if let picture = item.picture {
            let view = UIImageView(image: tinted(picture, resolved))
            view.tintColor = resolved
            let size = picture.size
            view.frame = CGRect(x: (origin + center - size.width / 2).rounded(.down) - origin,
                                y: (item.title == nil ? 31 : 24) - size.height / 2, width: size.width, height: size.height)
            parent.addSubview(view)
        }
        guard let title = item.title else { return }
        let text = label(title, font: Self.titleFont, color: resolved)
        let width = (textWidth(text) * scale).rounded(.up) / scale
        text.frame = CGRect(x: pixel(origin + center - width / 2) - origin, y: 39, width: width, height: 12)
        parent.addSubview(text)
    }

    // The bar shows a picture's shape in the item's color, unless the picture asks to keep its own.
    private func tinted(_ image: UIImage, _ color: UIColor) -> UIImage {
        guard image.renderingMode != .alwaysOriginal, let source = image.cgImage,
              let context = CGContext(data: nil, width: source.width, height: source.height, bitsPerComponent: 8,
                                      bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(),
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return image }
        let bounds = CGRect(x: 0, y: 0, width: source.width, height: source.height)
        context.draw(source, in: bounds)
        context.setBlendMode(.sourceIn)
        context.setFillColor(color.cgColor)
        context.fill(bounds)
        guard let result = context.makeImage() else { return image }
        return UIImage(cgImage: result, scale: image.scale, orientation: image.imageOrientation)
            .withRenderingMode(image.renderingMode)
    }
}
