// SPDX-License-Identifier: Apache-2.0
// The tab bar's look, its place under the keyboard, and what traps (docs/spec/SwiftUI/TabView.md).
import Glibc
import CoreGraphics
import SwiftUI
import UIKit

private func require(_ condition: Bool, _ message: String) {
    if !condition { fatalError(message) }
}

@MainActor private func settle(_ window: UIWindow) {
    waitForDeferredWork(window, seconds: 0.1)
}

@MainActor private func shown<Content: View>(_ root: Content, style: UIUserInterfaceStyle = .light) -> UIWindow {
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.overrideUserInterfaceStyle = style
    window.rootViewController = UIHostingController(rootView: root)
    window.makeKeyAndVisible()
    settle(window)
    return window
}

@MainActor private func subviews(_ view: UIView) -> [UIView] {
    [view] + view.subviews.flatMap { subviews($0) }
}

private func components(_ color: UIColor?) -> [CGFloat] {
    var red: CGFloat = -1, green: CGFloat = -1, blue: CGFloat = -1, alpha: CGFloat = -1
    require(color?.getRed(&red, green: &green, blue: &blue, alpha: &alpha) == true, "no color")
    return [red, green, blue, alpha]
}

private func near(_ a: CGFloat, _ b: CGFloat) -> Bool { abs(a - b) < 0.34 }

// The color of the middle pixel of an image view's image.
@MainActor private func ink(_ view: UIImageView) -> [Int] {
    let image = view.image!.cgImage!
    var bytes = [UInt8](repeating: 0, count: image.width * image.height * 4)
    bytes.withUnsafeMutableBytes { buffer in
        let context = CGContext(data: buffer.baseAddress, width: image.width, height: image.height, bitsPerComponent: 8,
                                bytesPerRow: image.width * 4, space: CGColorSpaceCreateDeviceRGB(),
                                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        context.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
    }
    let middle = (image.height / 2 * image.width + image.width / 2) * 4
    return (0..<3).map { Int(bytes[middle + $0]) }
}

@MainActor private func picture(_ mode: UIImage.RenderingMode) -> UIImage {
    UIGraphicsImageRenderer(size: CGSize(width: 24, height: 24)).image { context in
        UIColor(red: 1, green: 0, blue: 0, alpha: 1).setFill()
        context.fill(CGRect(x: 0, y: 0, width: 24, height: 24))
    }.withRenderingMode(mode)
}

private struct Bar: View {
    var body: some View {
        TabView {
            Tab { Color.clear } label: {
                Image(uiImage: picture(.alwaysTemplate))
                Text("One")
            }
            .badge(3)
            Tab { Color.clear } label: {
                Image(uiImage: picture(.alwaysOriginal))
                Text("Two")
            }
        }
    }
}

@MainActor private func look(_ style: UIUserInterfaceStyle) {
    let window = shown(Bar(), style: style)
    let all = subviews(window)
    let traits = UITraitCollection(userInterfaceStyle: style)
    let dark = style == .dark

    let titles = all.compactMap { $0 as? UILabel }.filter { $0.text == "One" }
    require(titles.count == 2, "a title is drawn in two layers, not \(titles.count)")
    let colors = titles.map { components($0.textColor.resolvedColor(with: traits)) }
    let plain = colors.firstIndex { abs($0[0] - $0[2]) < 0.1 }
    let tinted = colors.firstIndex { $0[2] - $0[0] > 0.5 }
    require(plain != nil && tinted != nil, "title colors \(colors)")
    require(dark ? colors[plain!][0] > 0.9 : colors[plain!][0] < 0.1, "unselected title \(colors[plain!])")

    // The plate of the selected item clips the tinted layer; the ground is under both.
    let plate = titles[tinted!].superview!.superview!
    require(plate.clipsToBounds, "the tinted layer is not clipped")
    require(near(plate.frame.width, 86) && plate.frame.height == 54 && plate.layer.cornerRadius == 27,
            "plate \(plate.frame) radius \(plate.layer.cornerRadius)")
    // TabView/tree_one_and_two_tabs records the tinted images before the selected view.
    let grounds = plate.superview!.subviews.prefix { $0 !== plate }.filter {
        $0.frame.height == 62 && $0.layer.cornerRadius == 31 && $0.frame.width > 172
    }
    require(grounds.count == 1, "expected one ground behind the selected plate")
    let ground = grounds[0]
    require(ground.frame.height == 62 && ground.layer.cornerRadius == 31 && ground.frame.width > 172,
            "ground \(ground.frame)")
    let groundColor = components(ground.backgroundColor), plateColor = components(plate.backgroundColor)
    require(dark ? groundColor[0] < 0.2 && plateColor[0] > groundColor[0] + 0.1
                 : groundColor[0] > 0.9 && plateColor[0] < groundColor[0] - 0.05,
            "ground \(groundColor) plate \(plateColor)")

    // TabView/tree_title_or_image_badges records a clear badge label in each item group.
    let badges = all.compactMap { $0 as? UILabel }.filter { $0.text == "3" }
    require(badges.filter { $0.backgroundColor == .clear && $0.textColor == .clear }.count == 2,
            "expected one clear badge label in each item group")
    let paintedBadges = badges.filter { $0.textColor == .white }
    require(badges.count == 3 && paintedBadges.count == 1, "expected one painted badge label")
    let badge = paintedBadges[0]
    let pill = badge.superview!
    let red = components(pill.backgroundColor?.resolvedColor(with: traits))
    require(red[0] > 0.8 && red[1] < 0.4 && red[2] < 0.4, "badge color \(red)")
    require(components(badge.textColor) == [1, 1, 1, 1], "badge text color")
    let frame = pill.convert(pill.bounds, to: window)
    // Item middle 158, half of a 24 point image, 4.67 back.
    require(near(frame.minX, 158 + 12 - 14.0 / 3) && near(frame.midY, 806.17) && near(frame.height, 55.0 / 3),
            "badge frame \(frame)")

    // A template takes the item's color in each layer; a picture that keeps its own stays red.
    let images = all.compactMap { $0 as? UIImageView }
    require(images.count == 4, "\(images.count) image views")
    let templates = images.filter { $0.image!.renderingMode == .alwaysTemplate }.map { ink($0) }
    require(templates.count == 2 && templates.contains { $0[2] > 200 && $0[0] < 60 }
                && templates.contains { abs($0[0] - $0[2]) < 30 && (dark ? $0[0] > 200 : $0[0] < 60) },
            "template colors \(templates)")
    let originals = images.filter { $0.image!.renderingMode == .alwaysOriginal }.map { ink($0) }
    require(originals.count == 2 && originals.allSatisfy { $0[0] > 200 && $0[1] < 60 && $0[2] < 60 },
            "original colors \(originals)")
    window.isHidden = true
}

@MainActor private final class Measured {
    var frame = CGRect.zero
    var inset: CGFloat = 0
}

@MainActor private func keyboard() {
    let measured = Measured()
    let window = shown(TabView {
        Tab("One", systemImage: "star") {
            GeometryReader { proxy in
                let _ = (measured.frame = proxy.frame(in: .global), measured.inset = proxy.safeAreaInsets.bottom)
                Color.clear
            }
        }
    })
    func title() -> CGRect {
        let label = subviews(window).compactMap { $0 as? UILabel }.first { $0.text == "One" }!
        return label.convert(label.bounds, to: window)
    }
    let resting = title()
    require(near(measured.frame.maxY, 791) && near(measured.inset, 83), "at rest \(measured.frame) \(measured.inset)")
    let field = UITextField(frame: CGRect(x: 0, y: 100, width: 200, height: 30))
    window.addSubview(field)
    require(field.becomeFirstResponder(), "no first responder")
    settle(window)
    require(title() == resting, "the bar moved to \(title()) from \(resting)")
    require(measured.frame.maxY < 700 && near(measured.inset, window.bounds.height - measured.frame.maxY),
            "content under a keyboard \(measured.frame) \(measured.inset)")
    field.resignFirstResponder()
    settle(window)
    require(near(measured.frame.maxY, 791) && near(measured.inset, 83), "after \(measured.frame) \(measured.inset)")
}

// A trait under another modifier of the body is not found.
private struct TaggedBelow: View {
    var body: some View { Text("Body").tag(2).padding() }
}
private struct BadgedBelow: View {
    var body: some View { Text("Body").badge(2).padding() }
}
@MainActor private var plainRuns = 0
private struct Plain: View {
    var body: some View {
        plainRuns += 1
        return Text("Plain")
    }
}
// The tag and the badge stand in a body, two custom views deep.
private struct Counting: View {
    @State private var count = 1
    var body: some View { Text("Body").onAppear { count = 7 }.tag(2).badge(count) }
}
private struct Wrapping: View {
    var body: some View { Counting().badge(9) }
}
private struct Itemed: View {
    var body: some View { Text("Body").tabItem { Text("Inner") } }
}
private struct LabeledBelow: View {
    var body: some View { Text("Body").tabItem { Text("Inner") }.padding() }
}

@MainActor private func bodyTraits() {
    let window = shown(TabView(selection: .constant(2)) {
        Plain().tabItem { Text("One") }.tag(1)
        Wrapping().tabItem { Text("Home") }
        Itemed()
    })
    let texts = subviews(window).compactMap { ($0 as? UILabel)?.text }
    // The inner badge counts, and the state of its view changes it.
    require(texts.contains("7") && !texts.contains("9") && !texts.contains("1"), "labels \(texts)")
    require(texts.contains("Inner"), "no label from a body in \(texts)")
    require(plainRuns == 0, "an unshown body without traits ran \(plainRuns) times")
    window.isHidden = true
}
private struct Badged: View {
    var body: some View { Text("Body").badge(2) }
}
private struct Labeled: View {
    var body: some View { Text("Body").tabItem { Text("Inner") } }
}
private struct Chosen: View {
    @State private var choice = 1
    var body: some View {
        Picker("", selection: $choice) {
            Text("A").tag(1)
            Text("B").tag(2)
        }
        .pickerStyle(.segmented)
    }
}

@main @MainActor struct TabBarLook {
    static func main() {
        switch CommandLine.arguments.dropFirst().first {
        case "look":
            look(.light)
            look(.dark)
        case "keyboard": keyboard()
        case "body-traits": bodyTraits()
        // A picker's own tags, and a badge that shows nothing or that iOS ignores, are no tab's traits.
        case "passes":
            _ = shown(TabView { Chosen().tabItem { Text("One") } })
            _ = shown(TabView { Tab("One", systemImage: "star") { Badged() } })
        case "tag-in-body": _ = shown(TabView { TaggedBelow().tabItem { Text("One") } })
        case "badge-in-body": _ = shown(TabView { BadgedBelow().tabItem { Text("One") } })
        case "item-in-body": _ = shown(TabView { Tab("One", systemImage: "star") { Labeled() } })
        case "item-below-in-body": _ = shown(TabView { LabeledBelow() })
        case "toolbar-badge":
            _ = shown(NavigationStack {
                Color.clear.toolbar { ToolbarItem { Text("Add").badge(1) } }
            })
        default: fatalError("unknown case")
        }
    }
}
