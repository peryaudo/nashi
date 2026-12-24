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
        case .symbol(let name): (picture, symbol) = (nil, name)
        case nil: (picture, symbol) = (nil, nil)
        }
    }

    var hasImage: Bool { picture != nil || symbol != nil }
    var imageSize: CGSize { symbol.map { SymbolBox($0).size } ?? picture?.size ?? .zero }
}

/// The box a symbol's image view takes in the bar.
private struct SymbolBox {
    let size: CGSize
    // Below the bar's top.
    let top: CGFloat

    // Memo, "The bar's geometry": the two recorded sizes, one width that a badge's place gives,
    // and for every other symbol the second box as the target's own look.
    init(_ name: String) {
        switch name {
        case "star": (size, top) = (CGSize(width: 91.0 / 3, height: 85.0 / 3), 9)
        case "house": (size, top) = (CGSize(width: 100.0 / 3, height: 29), 28.0 / 3)
        default: (size, top) = (CGSize(width: 29, height: 29), 28.0 / 3)
        }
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
    private static let height: CGFloat = 62
    private let controller = TabBarController(nibName: nil, bundle: nil)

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
        // The items' titles stand 86 points apart in a bar of two and a third less in a bar of three.
        let wanted = items.reduce(items.count < 3 ? 86 : 257.0 / 3) { max($0, $1.imageSize.width + 32) }
        let width = count > 0 ? max(0, min(wanted, (rect.width - 58) / count)) : 0
        let barWidth = count * width + 16
        let bar = CGRect(x: rect.midX - barWidth / 2, y: top, width: barWidth, height: Self.height)
        let attaching = engine.controller != nil && controller.parent !== engine.controller
        if attaching { engine.controller?.addChild(controller) }
        let view: UIView = controller.view
        let destination = engine.drawingView ?? host
        if view.superview !== destination { destination.addSubview(view) }
        destination.bringSubviewToFront(view)
        if attaching { controller.didMove(toParent: engine.controller) }
        view.frame = destination.convert(bar, from: host.window)
        view.isUserInteractionEnabled = false
        for subview in view.subviews { subview.removeFromSuperview() }
        guard count > 0 else { return [] }

        let dark = environment.colorScheme == .dark
        let ground = plate(CGRect(origin: .zero, size: bar.size), color: UIColor(white: dark ? 0.14 : 0.96, alpha: 0.96))
        view.addSubview(ground)
        let frames = items.indices.map { index in
            CGRect(x: bar.minX + 8 + CGFloat(index) * width, y: top, width: width, height: Self.height)
        }
        let scale = UIScreen.main.scale
        // The unselected layer, then the tinted copy seen through the selected item's plate.
        for (index, item) in items.enumerated() {
            let itemView = TabBarItemView(frame: frames[index].offsetBy(dx: -bar.minX, dy: -bar.minY))
            view.addSubview(itemView)
            fill(itemView, with: item, center: width / 2, origin: frames[index].minX, color: .label,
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
            let lens = plate(frames[selected].offsetBy(dx: -bar.minX, dy: -bar.minY).insetBy(dx: 0, dy: 4),
                             color: UIColor(white: dark ? 0.3 : 0.86, alpha: 1))
            lens.clipsToBounds = true
            view.addSubview(lens)
            for (index, item) in items.enumerated() {
                let copy = UIView(frame: frames[index].offsetBy(dx: -bar.minX - lens.frame.minX,
                                                               dy: -bar.minY - lens.frame.minY))
                lens.addSubview(copy)
                fill(copy, with: item, center: width / 2, origin: frames[index].minX, color: .systemBlue,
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

    private func plate(_ frame: CGRect, color: UIColor) -> UIView {
        let view = UIView(frame: frame)
        view.backgroundColor = color
        view.layer.cornerRadius = frame.height / 2
        return view
    }

    private func label(_ text: String, font: UIFont, color: UIColor) -> UILabel {
        let label = UILabel(frame: .zero)
        label.text = text
        label.font = font
        label.textColor = color
        return label
    }

    private func textWidth(_ label: UILabel) -> CGFloat {
        guard let text = label.text, let font = label.font else { return 0 }
        return (text as NSString).size(withAttributes: [.font: font]).width
    }

    // `origin` is the item's left edge in the window, on whose pixels and points images rest.
    private func fill(_ parent: UIView, with item: TabBarItem, center: CGFloat, origin: CGFloat, color: UIColor,
                      environment: EnvironmentValues, scale: CGFloat) {
        func pixel(_ value: CGFloat) -> CGFloat { (value * scale).rounded() / scale }
        let traits = UITraitCollection(userInterfaceStyle: environment.colorScheme == .dark ? .dark : .light)
        let resolved = color.resolvedColor(with: traits)
        if let name = item.symbol {
            let box = SymbolBox(name)
            // The bar takes the filled form where the set has one (memo D8).
            let ink = CGRect(x: (box.size.width - 22) / 2, y: (box.size.height - 22) / 2, width: 22, height: 22)
            let filled = SystemIcon.image(named: name + ".fill", weight: .regular, size: box.size, fitting: ink,
                                          color: resolved.cgColor, scale: scale)
            guard let image = filled ?? SystemIcon.image(named: name, weight: .regular, size: box.size, fitting: ink,
                                                         color: resolved.cgColor, scale: scale) else {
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
        let text = label(title, font: .systemFont(ofSize: 10, weight: .medium), color: color)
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
