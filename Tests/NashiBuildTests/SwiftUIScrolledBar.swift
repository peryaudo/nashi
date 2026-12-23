// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import UIKit
import CoreGraphics

/// The target's own look of a large-title bar over a list scrolled by `setContentOffset`.
@main @MainActor struct ScrolledBar {
    private struct Screen {
        let inlineAlpha: CGFloat
        /// The alpha of the list's view that holds the large title, and the darkest red under its label.
        let largeAlpha: CGFloat
        let largeInk: Int
        let classes: [String]
        let pixels: [UInt8]
        let width: Int

        func color(_ x: CGFloat, _ y: CGFloat) -> [Int] {
            let offset = (Int(y * 3) * width + Int(x * 3)) * 4
            return (0..<3).map { Int(pixels[offset + $0]) }
        }
    }

    static func main() {
        let host = UIHostingController(rootView: NavigationStack {
            List {
                Color(UIColor.blue).frame(height: 2000)
            }
            .listStyle(.plain)
            .navigationTitle("Marsh")
        })
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.overrideUserInterfaceStyle = .light
        window.rootViewController = host
        window.makeKeyAndVisible()
        defer { window.isHidden = true; window.rootViewController = nil }
        settle(window)
        let scroll = all(host.view).compactMap { $0 as? UIScrollView }.first!
        let rest = scroll.contentOffset.y

        func scrolled(_ distance: CGFloat) -> Screen {
            scroll.setContentOffset(CGPoint(x: 0, y: rest + distance), animated: false)
            settle(window)
            return read(host.view)
        }

        let top = scrolled(0)
        precondition(top.inlineAlpha == 0, "No inline title at the top")

        precondition(top.largeAlpha == 1 && top.largeInk < 60, "The large title at the top: \(top.largeInk)")

        let partly = scrolled(30)
        precondition(partly.inlineAlpha == 0, "No inline title while the large one is in sight")
        precondition(partly.classes.count == top.classes.count + 1, "One view joins the bar over scrolled content")

        precondition(partly.largeInk < 60, "The large title is clear while expanded: \(partly.largeInk)")
        for distance in [44, 48] as [CGFloat] {
            let near = scrolled(distance)
            precondition(near.largeAlpha == 1 && near.largeInk < 60,
                         "The large title is clear until it gives way at \(distance): \(near.largeInk)")
        }
        let last = scrolled(51)
        precondition(last.inlineAlpha == 0, "No inline title before the large one has left")
        precondition(last.largeAlpha == 1 && last.largeInk < 60, "The large title is clear at 51: \(last.largeInk)")
        precondition(scroll.contentOffset.y == rest + 51, "An expanded title leaves the offset as set")
        precondition(scrolled(52).inlineAlpha == 1, "The inline title once the large one has left")
        precondition(scroll.contentOffset.y == rest + 104, "Collapsing moves the offset by the title's height")

        // A blue row runs from the screen's top edge to below the bar.
        let far = scrolled(400)
        precondition(far.inlineAlpha == 1, "The inline title stays")
        let edge = far.color(380, 2), behind = far.color(380, 90), below = far.color(380, 200)
        precondition(below[0] < 20 && below[2] > 230, "Content under the fade's end keeps its strength: \(below)")
        precondition(edge[0] > 250 && edge[1] > 250, "Content is gone at the top edge: \(edge)")
        precondition(behind[0] > 180 && behind[0] < edge[0], "Content behind the title is faint, not gone: \(behind)")

        precondition(scrolled(0).inlineAlpha == 0, "Returning expands the title")
        precondition(scroll.contentOffset.y == rest - 52, "Expanding moves the offset by the title's height")
        precondition(scrolled(-20).inlineAlpha == 0, "No inline title above the top")
        precondition(scroll.contentOffset.y == rest - 20, "An offset above the top is kept")
        let back = scrolled(0)
        precondition(back.inlineAlpha == 0, "No inline title back at the top")
        precondition(back.classes == top.classes, "The tree is as before back at the top")
        precondition(back.pixels == top.pixels, "The screen is as before back at the top")

        shortAndShrinking()
    }

    private static func rows(_ count: Int) -> some View {
        NavigationStack {
            List {
                ForEach(0..<count, id: \.self) { _ in Color(UIColor.blue).frame(height: 100) }
            }
            .listStyle(.plain)
            .navigationTitle("Marsh")
        }
    }

    /// A layout that returns a collapsed list to its top brings the large title back.
    private static func shortAndShrinking() {
        let host = UIHostingController(rootView: rows(2))
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.overrideUserInterfaceStyle = .light
        window.rootViewController = host
        window.makeKeyAndVisible()
        defer { window.isHidden = true; window.rootViewController = nil }
        settle(window)
        let scroll = all(host.view).compactMap { $0 as? UIScrollView }.first!
        let rest = scroll.contentOffset.y

        func expanded(_ message: String) {
            settle(window)
            let screen = read(host.view)
            precondition(scroll.contentOffset.y == rest, "\(message): offset \(scroll.contentOffset.y - rest)")
            precondition(screen.inlineAlpha == 0 && screen.largeAlpha == 1 && screen.largeInk < 60,
                         "\(message): the large title shows")
        }

        for _ in 0..<2 {
            scroll.setContentOffset(CGPoint(x: 0, y: rest + 60), animated: false)
            expanded("A list whose content fits")
        }

        host.rootView = rows(40)
        settle(window)
        scroll.setContentOffset(CGPoint(x: 0, y: rest + 400), animated: false)
        settle(window)
        precondition(read(host.view).inlineAlpha == 1, "The long list collapses its title")
        host.rootView = rows(2)
        settle(window)
        expanded("A collapsed list whose rows are removed")
        precondition(all(host.view).contains { $0 === scroll }, "The list kept its scroll view")
    }

    private static func settle(_ window: UIWindow) {
        window.layoutIfNeeded()
        RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.05))
        window.layoutIfNeeded()
    }

    private static func all(_ view: UIView) -> [UIView] { [view] + view.subviews.flatMap { all($0) } }

    private static func read(_ view: UIView) -> Screen {
        let bar = all(view).compactMap { $0 as? UINavigationBar }.first!
        let inline = all(bar).compactMap { $0 as? UILabel }.filter { $0.font.pointSize == 17 }
        precondition(inline.count == 1, "The bar holds one inline title")
        // Drawing lays the bar out again, so what is read from its views is read first.
        let inlineAlpha = inline[0].superview!.alpha
        let size = view.bounds.size
        let format = UIGraphicsImageRendererFormat()
        format.scale = 3
        let image = UIGraphicsImageRenderer(size: size, format: format).image { _ in
            _ = view.drawHierarchy(in: view.bounds, afterScreenUpdates: true)
        }
        let width = Int(size.width) * 3, height = Int(size.height) * 3
        var bytes = [UInt8](repeating: 0, count: width * height * 4)
        bytes.withUnsafeMutableBytes { buffer in
            let context = CGContext(data: buffer.baseAddress, width: width, height: height, bitsPerComponent: 8,
                                    bytesPerRow: width * 4, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
            context.draw(image.cgImage!, in: CGRect(x: 0, y: 0, width: width, height: height))
        }
        let large = all(view).compactMap { $0 as? UILabel }.filter { $0.font.pointSize == 34 }
        precondition(large.count == 1, "The list holds one large title")
        let largeAlpha = large[0].superview!.alpha
        let box = large[0].convert(large[0].bounds, to: view)
        var ink = 255
        for y in max(0, Int(box.minY * 3))..<max(0, Int(box.maxY * 3)) {
            for x in Int(box.minX * 3)..<Int(box.maxX * 3) { ink = min(ink, Int(bytes[(y * width + x) * 4])) }
        }
        return Screen(inlineAlpha: inlineAlpha, largeAlpha: largeAlpha, largeInk: ink,
                      classes: all(view).map { String(describing: type(of: $0)) }, pixels: bytes, width: width)
    }
}
