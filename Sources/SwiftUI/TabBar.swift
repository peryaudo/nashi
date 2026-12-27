// SPDX-License-Identifier: Apache-2.0

// The tab bar's look (ADR-0301), placed as docs/spec/SwiftUI/TabView.md states.

import Foundation
import UIKit
import CoreGraphics
import QuartzCore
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

    func imageSize(compact: Bool, scale: CGFloat) -> CGSize {
        let size = imageSize
        guard compact, symbol != nil else { return size }
        // Compact items use a smaller symbol while retaining the symbol's proportions.
        func reduced(_ dimension: CGFloat) -> CGFloat {
            (dimension * (22.0 / 30) * scale).rounded() / scale
        }
        return CGSize(width: reduced(size.width), height: reduced(size.height))
    }
}

// Internal Swift ABI entry point defined in UIKit/UILabel.swift.
@_silgen_name("_NashiMakeTabBarLabel")
@MainActor private func nashiMakeTabBarLabel(_ frame: CGRect) -> UILabel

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

// A view of the bar that UIKit's recorded tree of an app holds as one of a private class (memo, "The bar in an app's window tree").
@MainActor private final class TabBarPart: UIView {}
@MainActor private final class UITabBar: UIView {}

@MainActor private final class TabBarController: UIViewController {
    let bar = UITabBar(frame: .zero)

    override func loadView() {
        view = TabBarPart(frame: .zero)
        view.addSubview(bar)
    }
}

/// The bar of one mounted tab view, a child of the hosting controller.
@MainActor internal final class TabBarMount {
    /// How far above the bottom of the safe area the content ends; in a compact height the bar rests on it.
    static let contentInset: CGFloat = 49
    static let compactInset: CGFloat = 44
    private static let titleFont = UIFont.systemFont(ofSize: 10, weight: .medium)
    private static let compactTitleFont = UIFont.systemFont(ofSize: 12, weight: .medium)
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

    func hide() {
        controller.bar.alpha = 0
        controller.bar.isHidden = true
    }

    func remove() {
        controller.willMove(toParent: nil)
        controller.viewIfLoaded?.removeFromSuperview()
        controller.removeFromParent()
    }

    /// Draws the bar with its top at `top`, and returns each item's rectangle in the window. In a compact height
    /// an item is 36 points high with its image beside its title.
    func show(_ items: [TabBarItem], selected: Int, top: CGFloat, compact: Bool, in rect: CGRect,
              container: CGRect, engine: ViewEngine,
              environment: EnvironmentValues, actions: [@MainActor () -> Void]) -> [CGRect] {
        guard let host = engine.host else { return [] }
        let scale = UIScreen.main.scale
        let frames: [CGRect]
        let bar: CGRect
        if compact {
            let widths = items.map(compactWidth)
            let total = widths.reduce(0, +) + 4 * CGFloat(max(items.count - 1, 0)) + 8
            let barLeft = (rect.midX - total / 2).rounded(.down)
            bar = CGRect(x: barLeft, y: top, width: total, height: Self.compactInset)
            var left = barLeft + 4
            frames = widths.map { width in
                defer { left += width + 4 }
                return CGRect(x: left, y: top + 4, width: width, height: Self.compactInset - 8)
            }
        } else {
            (frames, bar) = regularFrames(items, top: top, in: rect)
        }
        let attaching = engine.controller != nil && controller.parent !== engine.controller
        if attaching { engine.controller?.addChild(controller) }
        let mountView: UIView = controller.view
        let destination = engine.drawingView ?? host
        if mountView.superview !== destination { destination.addSubview(mountView) }
        destination.bringSubviewToFront(mountView)
        if attaching { controller.didMove(toParent: engine.controller) }
        let bounds = CGRect(
            x: container.minX, y: top, width: container.width, height: max(bar.height, container.maxY - top))
        mountView.frame = destination.convert(bounds, from: host.window)
        mountView.isUserInteractionEnabled = false
        let view = controller.bar
        view.frame = mountView.bounds
        view.bounds.origin = CGPoint(x: bounds.minX - bar.minX, y: bounds.minY - bar.minY)
        view.alpha = 1
        view.isHidden = false
        let tint = environment.tintColor ?? environment.resolved(.systemBlue)
        view.tintColor = tint
        for subview in view.subviews { subview.removeFromSuperview() }
        guard !items.isEmpty else { return [] }

        let dark = environment.colorScheme == .dark
        // The other items take neither the tint nor the label color (memo, "Under a tint").
        let plain = UIColor(white: (dark ? 243 : 25) / 255, alpha: 1)
        func part(_ index: Int) -> CGRect { frames[index].offsetBy(dx: -bar.minX, dy: -bar.minY) }
        let selectedInk = selectedColor(environment)
        func contents(_ parent: UIView, _ index: Int, color: UIColor, imageTint: UIColor, drawsTitle: Bool = true, drawsOnly: Bool = false) {
            fill(parent, with: items[index], compact: compact, size: frames[index].size, origin: frames[index].minX,
                 color: color, imageTint: imageTint, drawsTitle: drawsTitle, drawsOnly: drawsOnly, environment: environment, scale: scale)
        }
        // The two item layers carry the badge. A single foreground copy paints it over the lens.
        func badgePlate(_ index: Int, tint: UIColor, foreground: Bool) -> UIView? {
            let item = items[index]
            guard let text = item.badge else { return nil }
            let font = UIFont.systemFont(ofSize: 12)
            let badge = foreground ? label(text, font: font, color: .white) : nashiMakeDrawnLabel(.zero)
            badge.text = text
            badge.font = font
            badge.textColor = foreground ? .white : .clear
            badge.backgroundColor = .clear
            badge.tintColor = tint
            func pixelWidth(_ width: CGFloat) -> CGFloat { (width * scale).rounded(.up) / scale }
            let written = pixelWidth(textWidth(badge))
            let badgeWidth = max(55.0 / 3, written + 8)
            // A badge overlaps its image's trailing edge; over a title alone it starts 4 points before the middle.
            let lead = item.hasImage ? item.imageSize.width / 2 - 14.0 / 3 : -4
            let leftEdge = compact ? frames[index].maxX + 4 - badgeWidth : frames[index].midX + lead
            let scaled = leftEdge * scale
            let snappedLeft = (scaled + 0.001).rounded(.down) / scale
            // Keep the upright badge centered at its established placement as its label and plate narrow.
            let uprightWidth = (text as NSString).size(withAttributes: [.font: UIFont.systemFont(ofSize: 13)]).width
            let placementWidth = max(55.0 / 3, pixelWidth(uprightWidth) + 8)
            let left = compact ? snappedLeft : snappedLeft + (placementWidth - badgeWidth) / 2
            let pill = plate(CGRect(x: left - bar.minX, y: compact ? 4 : 6, width: badgeWidth, height: 55.0 / 3),
                             color: foreground ? .systemRed : .clear)
            let padding: CGFloat = foreground ? 0 : 1.5
            let verticalInset: CGFloat = foreground ? 0 : 2
            badge.frame = CGRect(x: (badgeWidth - written) / 2 - padding, y: verticalInset,
                                 width: written + 2 * padding, height: pill.bounds.height - 2 * verticalInset)
            badge.isAccessibilityElement = false
            pill.addSubview(badge)
            return pill
        }
        // UIKit holds every item twice, tinted and plain. The tinted ones lie under the bar's ground.
        for index in items.indices {
            let copy = TabBarPart(frame: part(index))
            view.addSubview(copy)
            contents(copy, index, color: selectedInk, imageTint: tint, drawsTitle: false)
            if let pill = badgePlate(index, tint: tint, foreground: false) { view.addSubview(pill) }
        }
        // The fill, shadow and rim of the shapes of a navigation bar; no glass (ADR-0301).
        let groundFill = dark ? UIColor(white: 25.0 / 255, alpha: 1)
            : UIColor(red: 251 / 255, green: 251 / 255, blue: 1, alpha: 1)
        let ground = plate(CGRect(origin: .zero, size: bar.size), color: groundFill)
        nashiSetLayerMaterialEdge(ground.layer)
        view.addSubview(ground)
        engine.coveringBars.append(ground)
        let lensFrame = items.indices.contains(selected) ? (compact ? part(selected) : part(selected).insetBy(dx: -4, dy: 4)) : nil
        if let lensFrame {
            let lens = UIView(frame: lensFrame)
            view.addSubview(lens)
            lens.addSubview(UIView(frame: lens.bounds))
            let second = UIView(frame: lens.bounds)
            // UIKit's recorded second view has no number for its corner radius.
            second.layer.cornerRadius = .nan
            lens.addSubview(second)
        }
        let paintedLens = lensFrame.map { compact ? $0 : part(selected).insetBy(dx: 0, dy: 4).integral }
        for index in items.indices {
            let itemView = TabBarItemView(frame: part(index))
            view.addSubview(itemView)
            contents(itemView, index, color: plain, imageTint: dark ? .white : .black)
            if environment.servesAccessibilityClient {
                // The item is the element; what it shows is not listed again.
                for label in itemView.subviews { label.isAccessibilityElement = false }
                itemView.isAccessibilityElement = true
                itemView.accessibilityLabel = items[index].title ?? ""
                itemView.accessibilityValue = items[index].badge
                itemView.accessibilityTraits = index == selected ? [.button, .selected] : .button
                itemView.activate = actions[index]
            }
            if let pill = badgePlate(index, tint: dark ? .white : .black, foreground: false) { view.addSubview(pill) }
        }
        // What shows through the lens: the tinted items once more, seen and not held by the window's tree.
        if let paintedLens {
            let window = plate(paintedLens, color: UIColor(white: dark ? 0.3 : 0.86, alpha: 1))
            window.bounds.origin = paintedLens.origin
            window.clipsToBounds = true
            view.addSubview(window)
            for index in items.indices {
                let copy = TabBarPart(frame: part(index))
                window.addSubview(copy)
                contents(copy, index, color: selectedInk, imageTint: tint, drawsOnly: true)
                for label in copy.subviews { label.isAccessibilityElement = false }
            }
        }
        for index in items.indices {
            if let pill = badgePlate(index, tint: .white, foreground: true) { view.addSubview(pill) }
        }
        return frames
    }

    private func regularFrames(_ items: [TabBarItem], top: CGFloat, in rect: CGRect) -> ([CGRect], CGRect) {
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
        let frames = zip(centers, widths).map { CGRect(x: rect.midX + $0 - $1 / 2, y: top, width: $1, height: Self.height) }
        return (frames, CGRect(x: barLeft, y: top, width: barRight - barLeft, height: Self.height))
    }

    // An image without a title has wider insets than an image followed by a title.
    private func compactWidth(_ item: TabBarItem) -> CGFloat {
        let scale = UIScreen.main.scale
        let title = item.title.map { (textWidth(label($0, font: Self.compactTitleFont, color: .label)) * scale).rounded() / scale }
        guard item.hasImage else { return 24 + (title ?? 0) }
        let image = item.imageSize(compact: true, scale: scale)
        guard let title else { return 24 + image.width + 18 }
        return 6 + image.width + 8 + title + 12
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
        let view = TabBarPart(frame: frame)
        view.backgroundColor = color
        view.layer.cornerRadius = frame.height / 2
        return view
    }

    private func label(_ text: String, font: UIFont, color: UIColor) -> UILabel {
        let label = nashiMakeTabBarLabel(.zero)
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
    private func fill(_ parent: UIView, with item: TabBarItem, compact: Bool, size itemSize: CGSize, origin: CGFloat,
                      color: UIColor, imageTint: UIColor, drawsTitle: Bool, drawsOnly: Bool, environment: EnvironmentValues, scale: CGFloat) {
        func pixel(_ value: CGFloat) -> CGFloat { (value * scale).rounded() / scale }
        let center = itemSize.width / 2
        let traits = environment.colorTraits
        let resolved = color.resolvedColor(with: traits)
        let imageSize = item.imageSize(compact: compact, scale: scale)
        let compactImageX: CGFloat = item.title == nil ? 24 : 6
        func show(_ image: UIImage, at frame: CGRect) {
            let view = UIImageView(image: drawsOnly ? image.withRenderingMode(.alwaysOriginal) : image)
            view.tintColor = imageTint
            view.frame = frame
            if drawsOnly {
                view.layer.backingView = nil
                parent.layer.addSublayer(view.layer)
            } else {
                parent.addSubview(view)
            }
        }
        if let name = item.symbol {
            let box = SymbolBox(name)
            // The bar takes the filled form where the set has one (memo D8). Where the symbol has no
            // recorded box, the icon takes a square of 22 points, a choice of the target's look.
            func drawn(_ name: String) -> UIImage? {
                let inkSize: CGFloat = compact ? 16 : 22
                let ink = CGRect(x: (imageSize.width - inkSize) / 2, y: (imageSize.height - inkSize) / 2,
                                 width: inkSize, height: inkSize)
                return SystemIcon.mark(named: name, pointSize: compact ? 12 : 17, weight: .regular, scale: .medium, size: imageSize,
                                       color: resolved.cgColor, screenScale: scale)
                    ?? SystemIcon.image(named: name, weight: .regular, size: imageSize, fitting: ink,
                                        color: resolved.cgColor, scale: scale)
            }
            guard let image = drawn(name + ".fill") ?? drawn(name) else {
                nashiUnimplemented("Tab.init(_:systemImage:content:)")
            }
            let x = compact ? compactImageX : pixel(origin + center - imageSize.width / 2) - origin
            let y = compact ? pixel((itemSize.height - imageSize.height) / 2) : item.title == nil ? box.top + 7 : box.top
            show(image, at: CGRect(origin: CGPoint(x: x, y: y), size: imageSize))
        } else if let picture = item.picture {
            let size = picture.size
            let x = compact ? compactImageX : (origin + center - size.width / 2).rounded(.down) - origin
            let y = compact ? pixel((itemSize.height - size.height) / 2) : (item.title == nil ? 31 : 24) - size.height / 2
            show(tinted(picture, resolved), at: CGRect(origin: CGPoint(x: x, y: y), size: size))
        } else if !drawsOnly && item.title != nil {
            let frame = compact ? CGRect(x: 5, y: itemSize.height / 2, width: 1, height: 1)
                : CGRect(x: (origin + center).rounded() - origin, y: 71.0 / 3, width: 1, height: 2.0 / 3)
            let empty = UIImageView(frame: frame)
            empty.tintColor = imageTint
            parent.addSubview(empty)
        }
        guard drawsTitle, let title = item.title else { return }
        let text = label(title, font: compact ? Self.compactTitleFont : Self.titleFont, color: resolved)
        let width = (textWidth(text) * scale).rounded(.up) / scale
        if compact {
            text.frame = CGRect(x: 14 + imageSize.width, y: 11, width: width, height: 43.0 / 3)
        } else {
            text.frame = CGRect(x: pixel(origin + center - width / 2) - origin, y: 39, width: width, height: 12)
        }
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
