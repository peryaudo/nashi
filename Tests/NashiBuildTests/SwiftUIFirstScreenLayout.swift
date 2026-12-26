// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import UIKit
import QuartzCore
import CoreGraphics

private struct Frames: PreferenceKey {
    static let defaultValue: [String: [CGRect]] = [:]
    static func reduce(value: inout [String: [CGRect]], nextValue: () -> [String: [CGRect]]) {
        value.merge(nextValue(), uniquingKeysWith: { $0 + $1 })
    }
}

private final class PlacedTouch: UITouch {
    private let point: CGPoint
    init(_ point: CGPoint) { self.point = point; super.init() }
    override func location(in view: UIView?) -> CGPoint { point }
}

@MainActor private final class Measurements {
    var frames: [String: [CGRect]] = [:]
}

private extension View {
    func measured(_ key: String) -> some View {
        background {
            GeometryReader { proxy in
                Color.clear.preference(key: Frames.self, value: [key: [proxy.frame(in: .global)]])
            }
        }
    }
}

private struct BareStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View { configuration.label }
}

@main @MainActor struct FirstScreenLayout {
    static func main() {
        groupModifiers()
        overlayAxes()
        groupBackgroundControls()
        navigationPlacement()
        navigationMaterialAfterContentChange()
        switchFillTransitions()
        collectionLinkText()
        fittingListIndicator()
        touchedListIndicator()
        searchPlaceholderPixels()
        sectionCardPixels()
        sectionCardPixelsAfterRemoval()
        sectionCardPixelsByRowHeight()
        sectionCardPixelsAfterScrolling()
        toolbarButtonShapePixels()
    }

    /// The colors of the window's drawing at points of the window, drawn once at one pixel a point.
    private static func drawing(_ window: UIWindow, at points: [CGPoint]) -> [[Int]] {
        let width = Int(window.bounds.width), height = Int(window.bounds.height)
        let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
                                space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        context.translateBy(x: 0, y: CGFloat(height))
        context.scaleBy(x: 1, y: -1)
        window.layer.render(in: context)
        let data = context.data!.assumingMemoryBound(to: UInt8.self)
        return points.map { point in
            (0..<4).map { Int(data[(Int(point.y) * width + Int(point.x)) * 4 + $0]) }
        }
    }

    private static func sectionCardPixels() {
        let ground = [242, 242, 247, 255], fill = [32, 104, 196, 255]
        let read = Measurements()
        @MainActor func row(_ key: String) -> some View {
            Color.clear.frame(height: 40).measured(key).background {
                Color(UIColor(red: 32/255, green: 104/255, blue: 196/255, alpha: 1)).padding(-40)
            }
        }
        let list = List {
            Section { row("top"); row("middle"); row("bottom") }
            Section { row("alone") }
        }
        @MainActor func inspect<V: View>(_ root: V, check: @MainActor (UIWindow, [CGRect]) -> Void) {
            read.frames = [:]
            mounted(root.onPreferenceChange(Frames.self) { read.frames = $0 }) { _, window in
                // A row of 40 points of content is 70 high and has 16 points of margin.
                let cards = ["top", "bottom", "alone"].map { key in
                    CGRect(x: 16, y: read.frames[key]!.first!.minY - 15, width: window.bounds.width - 32, height: 70)
                }
                check(window, cards)
            }
        }
        inspect(list) { window, rows in
            let (top, bottom, alone) = (rows[0], rows[1], rows[2])
            let outside = drawing(window, at: [
                CGPoint(x: top.minX + 5, y: top.minY + 5), CGPoint(x: top.maxX - 6, y: top.minY + 5),
                CGPoint(x: bottom.minX + 5, y: bottom.maxY - 6), CGPoint(x: bottom.maxX - 6, y: bottom.maxY - 6),
                CGPoint(x: alone.minX + 5, y: alone.minY + 5), CGPoint(x: alone.maxX - 6, y: alone.maxY - 6)])
            precondition(outside.allSatisfy { $0 == ground }, "a card's corner is not clipped: \(outside)")
            // A row between the ends cuts its oversized fill at the card's sides too.
            let beside = drawing(window, at: [
                CGPoint(x: top.minX - 5, y: top.maxY + 35), CGPoint(x: top.maxX + 4, y: top.maxY + 35)])
            precondition(beside.allSatisfy { $0 == ground }, "a middle row paints beside its card: \(beside)")
            let inside = drawing(window, at: [
                CGPoint(x: top.minX + 10, y: top.minY + 10), CGPoint(x: alone.maxX - 11, y: alone.maxY - 11),
                CGPoint(x: top.minX + 1, y: top.minY + 45), CGPoint(x: top.minX + 1, y: top.maxY - 3),
                CGPoint(x: bottom.minX + 1, y: bottom.minY + 3), CGPoint(x: top.midX, y: top.minY + 1)])
            precondition(inside.allSatisfy { $0 == fill }, "a card is clipped where it is square: \(inside)")
        }
        inspect(list.listStyle(GroupedListStyle())) { window, rows in
            let corner = drawing(window, at: [CGPoint(x: 1, y: rows[0].minY + 3)])
            precondition(corner == [fill], "a grouped section has a rounded corner: \(corner)")
        }
    }

    private static func sectionCardPixelsAfterRemoval() {
        let ground = [242, 242, 247, 255], fill = [32, 104, 196, 255]
        let read = Measurements()
        func list(_ values: [Int]) -> some View {
            List {
                ForEach(values, id: \.self) { value in
                    Color.clear.frame(height: 40).measured("\(value)").background {
                        Color(UIColor(red: 32/255, green: 104/255, blue: 196/255, alpha: 1)).padding(-40)
                    }
                }
            }.onPreferenceChange(Frames.self) { read.frames = $0 }
        }
        for remaining in [[2, 3], [1, 2]] {
            mounted(list([1, 2, 3])) { host, window in
                let top = read.frames["1"]!.first!.minY - 15
                read.frames = [:]
                host.rootView = list(remaining)
                window.layoutIfNeeded()
                // Two rows of 70 points from where the card began, and the place of the removed third.
                let card = CGRect(x: 16, y: top, width: window.bounds.width - 32, height: 140)
                let outside = drawing(window, at: [
                    CGPoint(x: card.minX + 5, y: card.minY + 5), CGPoint(x: card.maxX - 6, y: card.minY + 5),
                    CGPoint(x: card.minX + 5, y: card.maxY - 6), CGPoint(x: card.maxX - 6, y: card.maxY - 6),
                    CGPoint(x: card.midX, y: card.maxY + 10), CGPoint(x: card.minX + 1, y: card.maxY + 68)])
                precondition(outside.allSatisfy { $0 == ground }, "after removal to \(remaining): \(outside)")
                let inside = drawing(window, at: [
                    CGPoint(x: card.minX + 10, y: card.minY + 10), CGPoint(x: card.maxX - 11, y: card.maxY - 11)])
                precondition(inside.allSatisfy { $0 == fill }, "the card after removal to \(remaining): \(inside)")
            }
        }
    }

    private static func sectionCardPixelsByRowHeight() {
        let ground = [242, 242, 247, 255], fill = [32, 104, 196, 255]
        let read = Measurements()
        // Content of 14 points makes the shortest row, 52 high; 100 points a row of 130, whole at both ends.
        // The numbers are how far down, in pixels at three a point, the card begins in its first two pixel columns.
        for (height, row, begins) in [(14.0, 52.0, [69, 63]), (100.0, 130.0, [92, 73])] {
            read.frames = [:]
            let list = List {
                Color.clear.frame(height: height).measured("row").background {
                    Color(UIColor(red: 32/255, green: 104/255, blue: 196/255, alpha: 1)).padding(-70)
                }
            }.onPreferenceChange(Frames.self) { read.frames = $0 }
            mounted(list) { _, window in
                let top = read.frames["row"]!.first!.midY - row / 2
                for bottom in [false, true] {
                    // A strip three pixels wide and 40 points long, in from the card's left corner.
                    let strip = pixels(window, in: CGRect(x: 16, y: bottom ? top + row - 40 : top, width: 1, height: 40))
                    for (column, first) in begins.enumerated() {
                        func color(_ line: Int) -> [Int] { strip[(bottom ? 119 - line : line) * 3 + column] }
                        func isCard(_ line: Int) -> Bool {
                            let distance = { (other: [Int]) in zip(color(line), other).reduce(0) { $0 + abs($1.0 - $1.1) } }
                            return distance(fill) < distance(ground)
                        }
                        let found = (0..<120).first(where: isCard)
                        precondition(found == first,
                                     "a row of \(row), column \(column), bottom \(bottom): \(String(describing: found))")
                    }
                }
            }
        }
    }

    private static func sectionCardPixelsAfterScrolling() {
        let ground = [242, 242, 247, 255], fill = [32, 104, 196, 255]
        let list = List {
            ForEach(0..<30, id: \.self) { _ in
                Color.clear.frame(height: 40).background {
                    Color(UIColor(red: 32/255, green: 104/255, blue: 196/255, alpha: 1)).padding(-40)
                }
            }
        }
        mounted(list) { host, window in
            // The last row is out of sight at first and is clipped once it is scrolled into view.
            let scroll = descendants(host.view, of: UIScrollView.self).first!
            // Rows out of sight have estimated heights, so the end moves as they are measured.
            for _ in 0..<4 {
                scroll.setContentOffset(CGPoint(x: 0, y: scroll.contentSize.height - scroll.bounds.height), animated: false)
                window.layoutIfNeeded()
            }
            // The content ends 20 points below the last card.
            let bottom = scroll.convert(CGPoint(x: 0, y: scroll.contentSize.height - 20), to: window).y
            precondition(bottom < window.bounds.maxY, "the last row is not in sight: \(bottom)")
            let corner = drawing(window, at: [CGPoint(x: 21, y: bottom - 6), CGPoint(x: 11, y: bottom - 35)])
            precondition(corner == [ground, ground], "a scrolled card is not clipped: \(corner)")
            let inside = drawing(window, at: [CGPoint(x: 26, y: bottom - 11)])
            precondition(inside == [fill], "a scrolled card: \(inside)")
        }
    }

    private static func toolbarButtonShapePixels() {
        let shapeColor = [251, 251, 255, 255], ground = [242, 242, 247, 255]
        // The ground under a shape's soft shadow.
        func shaded(_ pixel: [Int]) -> Bool {
            pixel[3] == 255 && (0..<3).allSatisfy { (2...12).contains(ground[$0] - pixel[$0]) }
        }
        func content<Item: View>(_ item: Item) -> some View {
            NavigationStack {
                List { Text("Oak") }.navigationTitle("Grove").toolbar { ToolbarItem { item } }
            }
        }
        @MainActor func inspect<V: View>(_ root: V, inset: CGFloat? = 16, shaped: Bool) {
            mounted(root) { host, window in
                let bar = descendants(host.view, of: UINavigationBar.self).first!
                // The item's view has the frame of its text.
                let item = everyView(bar).first {
                    String(describing: type(of: $0)) == "NavigationToolbarHostingView"
                }!
                let text = item.convert(item.bounds, to: window)
                precondition(!shaped || inset == nil || text.width > 36, "the item is cut: \(text.width)")
                // The text in its middle, `inset` past it on each side, 44 high, ending 16 from the bar's edge;
                // without an inset the text is cut and the shape is 44 wide.
                precondition(inset != nil || text.width <= 36, "the text is not cut: \(text.width)")
                let past = inset ?? (44 - text.width) / 2
                let shape = CGRect(x: text.minX - past, y: text.midY - 22, width: text.width + 2 * past, height: 44)
                precondition(!shaped || abs(shape.maxX - (window.bounds.maxX - 16)) < 0.5, "the shape ends at \(shape.maxX)")
                let inside = drawing(window, at: [
                    CGPoint(x: shape.minX + 3, y: shape.midY), CGPoint(x: shape.maxX - 4, y: shape.midY),
                    CGPoint(x: shape.midX, y: shape.minY + 2), CGPoint(x: shape.midX, y: shape.maxY - 3)])
                let outside = drawing(window, at: [
                    CGPoint(x: shape.minX - 2, y: shape.midY), CGPoint(x: shape.maxX + 2, y: shape.midY),
                    CGPoint(x: shape.midX, y: shape.minY - 2), CGPoint(x: shape.minX + 3, y: shape.minY + 3),
                    CGPoint(x: shape.maxX - 4, y: shape.maxY - 4)])
                precondition(inside.allSatisfy { $0 == (shaped ? shapeColor : ground) }, "behind the button: \(inside)")
                precondition(outside.allSatisfy { shaped ? shaded($0) : $0 == ground }, "around the button: \(outside)")
            }
        }
        inspect(content(Button(action: {}) { Text("Plant") }), shaped: true)
        // An item that is no button has the shape 4 past it; a hidden one has none.
        inspect(content(Color.clear.frame(width: 50, height: 20)), inset: 4, shaped: true)
        // A link has a button's shape. It and a button of the app's own style keep their whole title, as does a field.
        inspect(content(NavigationLink { Text("Twig") } label: { Text("Plantation") }), shaped: true)
        inspect(content(Button(action: {}) { Text("Plantation") }.buttonStyle(BareStyle())), inset: 4, shaped: true)
        inspect(content(TextField("Plantation", text: .constant("")).frame(minWidth: 60)), inset: 4, shaped: true)
        // A text that is no button is cut to what the smallest capsule holds.
        inspect(content(Text("Plant")), inset: nil, shaped: true)
        inspect(content(Text("Plant").hidden()), inset: 4, shaped: false)
        // A text too narrow to fill the item's capsule: the shape is that capsule, 44 wide around it.
        mounted(content(Button(action: {}) { Text("A") })) { host, window in
            let bar = descendants(host.view, of: UINavigationBar.self).first!
            let item = everyView(bar).first {
                String(describing: type(of: $0)) == "NavigationToolbarHostingView"
            }!
            let text = item.convert(item.bounds, to: window)
            precondition(text.width < 16, "the title is not narrow: \(text.width)")
            let shape = CGRect(x: text.midX - 22, y: text.midY - 22, width: 44, height: 44)
            let inside = drawing(window, at: [
                CGPoint(x: shape.minX + 2, y: shape.midY), CGPoint(x: shape.maxX - 3, y: shape.midY),
                CGPoint(x: shape.midX, y: shape.minY + 2), CGPoint(x: shape.midX, y: shape.maxY - 3)])
            precondition(inside.allSatisfy { $0 == shapeColor }, "behind the narrow button: \(inside)")
            let outside = drawing(window, at: [
                CGPoint(x: shape.minX - 2, y: shape.midY), CGPoint(x: shape.maxX + 2, y: shape.midY),
                CGPoint(x: shape.minX + 4, y: shape.minY + 4), CGPoint(x: shape.maxX - 5, y: shape.minY + 4),
                CGPoint(x: shape.minX + 4, y: shape.maxY - 5), CGPoint(x: shape.maxX - 5, y: shape.maxY - 5)])
            precondition(outside.allSatisfy(shaded), "around the narrow button: \(outside)")
        }
    }

    private static func fittingListIndicator() {
        mounted(NavigationStack { List { Text("Alder"); Text("Hazel") } }) { host, window in
            @MainActor func scroll() -> UIScrollView { descendants(host.view, of: UIScrollView.self)[0] }
            @MainActor func length() -> CGFloat {
                let marks = scroll().subviews.filter { $0.frame.width == 3 }
                precondition(marks.count == 1)
                return marks[0].frame.height
            }
            window.layoutIfNeeded()
            precondition(length() == 7)
            host.additionalSafeAreaInsets.bottom = 250
            host.view.setNeedsLayout()
            window.layoutIfNeeded()
            let inset = scroll().adjustedContentInset
            precondition(inset.bottom > 250)
            // Without a large title the track is padded by the insets, so the content alone has a share.
            precondition(length() == scroll().contentSize.height - 6)
        }
    }

    private static func touchedListIndicator() {
        mounted(NavigationStack { List { Text("Alder"); Text("Hazel") }.navigationTitle("Trees") }) { host, window in
            let scroll = descendants(host.view, of: UIScrollView.self)[0]
            @MainActor func length() -> CGFloat {
                let marks = scroll.subviews.filter { $0.frame.width == 3 }
                precondition(marks.count == 1)
                return marks[0].frame.height
            }
            window.layoutIfNeeded()
            precondition(length() == 7)
            // A touch over the rows reaches the hosting view, which tells the list under it; one in
            // the area a bar covers does not.
            host.view.touchesBegan([PlacedTouch(CGPoint(x: 200, y: 20))], with: nil)
            window.layoutIfNeeded()
            precondition(length() == 7)
            host.view.touchesBegan([PlacedTouch(CGPoint(x: 200, y: 400))], with: nil)
            window.layoutIfNeeded()
            let inset = scroll.adjustedContentInset
            // A large title is 52 points of the top inset; the lower padding is at least 62.
            precondition(length() == scroll.contentSize.height + 52 + inset.bottom - max(inset.bottom, 62) - 6)
        }
    }

    private static func pixels(_ view: UIView, in rect: CGRect) -> [[Int]] {
        // At the screen scale a layer's own bitmap is copied pixel for pixel.
        let scale = UIScreen.main.scale
        let width = Int((view.bounds.width * scale).rounded(.up)), height = Int((view.bounds.height * scale).rounded(.up))
        let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
                                space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        context.translateBy(x: 0, y: CGFloat(height))
        context.scaleBy(x: scale, y: -scale)
        view.layer.render(in: context)
        let data = context.data!.assumingMemoryBound(to: UInt8.self)
        return (Int(rect.minY * scale)..<Int(rect.maxY * scale)).flatMap { y in
            (Int(rect.minX * scale)..<Int(rect.maxX * scale)).map { x in (0..<4).map { Int(data[(y * width + x) * 4 + $0]) } }
        }
    }

    private static func searchPlaceholderPixels() {
        func isPrompt(_ pixel: [Int]) -> Bool {
            zip(pixel, [113, 113, 115, 255]).allSatisfy { abs($0 - $1) <= 1 }
        }
        func content(_ query: String, prompt: String) -> some View {
            NavigationStack {
                List { Text("Oak") }.searchable(text: .constant(query), prompt: Text(prompt)).navigationTitle("Grove")
            }
        }
        func inspect(_ query: String, prompt: String, check: @MainActor ([[Int]]) -> Void) {
            mounted(content(query, prompt: prompt)) { host, _ in
                let field = descendants(host.view, of: UISearchTextField.self).first!
                // Right of the magnifier, over the height of the text line.
                check(pixels(field, in: CGRect(x: 37, y: 4, width: 90, height: 21)))
            }
        }
        inspect("", prompt: "Find a tree") { drawn in
            let inked = drawn.filter { $0[3] > 0 }
            precondition(inked.count > 20, "the placeholder is not drawn")
            // The oracle's darkest point of a prompt (SystemFont/resting_prompt_ink), opaque.
            let strongest = inked.max { $0[3] < $1[3] }!
            precondition(isPrompt(strongest), "the placeholder is not in the placeholder color: \(strongest)")
        }
        inspect("", prompt: "") { drawn in precondition(drawn.allSatisfy { $0[3] == 0 }, "an empty prompt draws") }
        var alone: [[Int]] = []
        inspect("Elm", prompt: "") { alone = $0 }
        precondition(alone.contains { $0[3] > 200 && $0[0] == 0 && $0[2] == 0 }, "the query is not drawn in the label color")
        inspect("Elm", prompt: "Find a tree") { drawn in
            precondition(drawn == alone, "the placeholder is drawn under a query")
        }
        mounted(content("Elm", prompt: "Find a tree")) { host, window in
            host.rootView = content("", prompt: "Find a tree")
            waitForDeferredWork(window)
            let field = descendants(host.view, of: UISearchTextField.self).first!
            let strongest = pixels(field, in: CGRect(x: 37, y: 4, width: 90, height: 21)).max { $0[3] < $1[3] }!
            precondition(field.text == "" && isPrompt(strongest), "a cleared field draws no placeholder: \(strongest)")
        }
    }

    private static func mounted<V: View>(_ root: V, check: @MainActor (UIHostingController<V>, UIWindow) -> Void) {
        let host = UIHostingController(rootView: root)
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.rootViewController = host
        window.makeKeyAndVisible()
        defer { window.isHidden = true; window.rootViewController = nil }
        window.layoutIfNeeded()
        check(host, window)
    }

    private static func descendants<T: UIView>(_ root: UIView, of type: T.Type) -> [T] {
        (root as? T).map { [$0] } ?? root.subviews.flatMap { descendants($0, of: type) }
    }

    private static func everyView(_ root: UIView) -> [UIView] {
        [root] + root.subviews.flatMap { everyView($0) }
    }

    private static func groupModifiers() {
        let content = HStack(spacing: 5) {
            Group { Color.red; Color(UIColor.blue) }.frame(width: 23, height: 31).padding(4)
        }
        let host = UIHostingController(rootView: content)
        precondition(host.sizeThatFits(in: CGSize(width: 200, height: 200)) == CGSize(width: 67, height: 39))
    }

    private static func overlayAxes() {
        let read = Measurements()
        let content = Color.clear.frame(width: 120, height: 120).overlay(
            HStack(spacing: 7) {
                Group {
                    Color.red.frame(width: 21, height: 13).measured("left")
                    Color(UIColor.blue).frame(width: 21, height: 13).measured("right")
                }.padding(3).background { Color.clear.measured("horizontalBackground") }
                Color.red.frame(width: 15, height: 13).measured("horizontalNeighbor")
            }
        ).overlay(
            VStack(spacing: 9) {
                Group {
                    Color.red.frame(width: 17, height: 19).measured("top")
                    Color(UIColor.blue).frame(width: 17, height: 19).measured("bottom")
                }.padding(2).background { Color.clear.measured("verticalBackground") }
                Color.red.frame(width: 17, height: 11).measured("verticalNeighbor")
            }
        ).onPreferenceChange(Frames.self) { read.frames = $0 }
        mounted(content) { _, _ in
            let left = read.frames["left"]!.first!, right = read.frames["right"]!.first!
            let top = read.frames["top"]!.first!, bottom = read.frames["bottom"]!.first!
            precondition(right.minX - left.maxX == 13 && right.midY == left.midY)
            precondition(read.frames["horizontalNeighbor"]!.first!.minX - right.maxX == 10)
            precondition(read.frames["horizontalBackground"]! == [left.insetBy(dx: -3, dy: -3), right.insetBy(dx: -3, dy: -3)])
            precondition(bottom.minY - top.maxY == 13 && bottom.midX == top.midX)
            precondition(read.frames["verticalNeighbor"]!.first!.minY - bottom.maxY == 11)
            precondition(read.frames["verticalBackground"]! == [top.insetBy(dx: -2, dy: -2), bottom.insetBy(dx: -2, dy: -2)])
        }
    }

    private static func groupBackgroundControls() {
        let content = VStack(spacing: 12) {
            Group {
                Color.clear.frame(width: 100, height: 36)
                Color.clear.frame(width: 100, height: 36)
            }.background {
                Toggle(isOn: .constant(false)) { Color.clear.frame(width: 20, height: 12) }
            }
        }
        mounted(content) { host, window in
            let switches = descendants(host.view, of: UISwitch.self)
            precondition(switches.count == 2 && switches[0] !== switches[1])
            let first = switches[0].convert(switches[0].bounds, to: window)
            let second = switches[1].convert(switches[1].bounds, to: window)
            precondition(second.minY - first.minY == 48 && first.minX == second.minX)
        }
    }

    private static func navigationPlacement() {
        @MainActor func layout<V: View>(_ root: V) -> CGRect {
            var placement = CGRect.zero
            mounted(root) { host, window in
                let bar = descendants(host.view, of: UINavigationBar.self).first!
                let frame = bar.convert(bar.bounds, to: window)
                precondition(window.safeAreaInsets.top > 0 && frame.height > 0)
                precondition(frame.minY >= window.safeAreaInsets.top)
                precondition(frame.maxY <= window.bounds.maxY - window.safeAreaInsets.bottom)
                precondition(!descendants(bar, of: UILabel.self).contains { $0.font.pointSize == 34 })
                let scroll = descendants(host.view, of: UIScrollView.self).first!
                precondition(descendants(scroll, of: UILabel.self).contains { $0.font.pointSize == 34 && $0.text == "Trees" })
                placement = scroll.convert(scroll.bounds, to: window)
                precondition(placement.height > 0)
            }
            return placement
        }
        let direct = NavigationStack { List { Text("Maple") }.navigationTitle("Trees") }.ignoresSafeArea()
        let show = true
        let conditional = NavigationStack {
            if show { List { Text("Maple") }.navigationTitle("Trees") }
        }.ignoresSafeArea()
        precondition(layout(direct) == layout(conditional))
    }

    private static func navigationMaterialAfterContentChange() {
        func content(_ loaded: Bool, button: Bool = true) -> some View {
            NavigationStack {
                Group {
                    if loaded {
                        List { Text("Oak"); Text("Birch") }
                            .searchable(text: .constant(""))
                            .refreshable {}
                            .toolbar { ToolbarItem { if button { Button(action: {}) { Text("Add") } } } }
                    } else {
                        Text("Loading")
                    }
                }.navigationTitle("Woodland")
            }
        }
        mounted(content(true, button: false)) { host, _ in
            let scroll = descendants(host.view, of: UIScrollView.self).first!
            let materials = descendants(scroll, of: UIImageView.self)
            precondition(materials.contains { $0.isHidden && $0.bounds == .zero })
            precondition(!materials.contains { $0.bounds.height == 332 })
        }
        // A toolbar button shows the upper image on a first screen mounted with its list.
        mounted(content(true)) { host, window in
            let scroll = descendants(host.view, of: UIScrollView.self).first!
            let materials = descendants(scroll, of: UIImageView.self)
            precondition(!materials.contains { $0.isHidden && $0.bounds == .zero })
            let top = materials.first { $0.bounds.height == 332 }!
            let viewport = scroll.convert(scroll.bounds, to: window)
            precondition(!top.isHidden && abs(top.alpha - 0.01) < 0.0001)
            precondition(top.convert(top.bounds, to: window) == CGRect(x: viewport.minX - 120, y: viewport.minY - 166, width: viewport.width + 240, height: 332))
        }
        mounted(content(false)) { host, window in
            host.rootView = content(true)
            window.layoutIfNeeded()
            let scroll = descendants(host.view, of: UIScrollView.self).first!
            let title = descendants(scroll, of: UILabel.self).filter { $0.font.pointSize == 34 }
            precondition(title.count == 1 && title[0].text == "Woodland")
            let titleFrame = title[0].convert(title[0].bounds, to: window)
            let bar = descendants(host.view, of: UINavigationBar.self).first!
            let barFrame = bar.convert(bar.bounds, to: window)
            precondition(abs(titleFrame.minY - (barFrame.minY + 173 / 3)) < 0.001)
            let materials = descendants(scroll, of: UIImageView.self)
            guard let top = materials.first(where: { $0.bounds.height == 332 }), !top.isHidden else {
                preconditionFailure("Expanded top material must be installed with scrolling content")
            }
            let bottom = materials.first { $0.bounds.height == 272 }!
            precondition(!bottom.isHidden)
            let viewport = scroll.convert(scroll.bounds, to: window)
            precondition(top.convert(top.bounds, to: window) == CGRect(x: viewport.minX - 120, y: viewport.minY - 166, width: viewport.width + 240, height: 332))
            precondition(bottom.convert(bottom.bounds, to: window) == CGRect(x: viewport.minX - 120, y: viewport.maxY - 136, width: viewport.width + 240, height: 272))
            precondition(materials.firstIndex(of: top)! < materials.firstIndex(of: bottom)!)
            for image in [top, bottom] {
                let group = image.superview!
                precondition(group.subviews.count == 3 && group.subviews[2] === image)
                precondition(group.subviews[0].frame == group.bounds && group.subviews[1].frame == group.bounds)
                precondition(abs(image.alpha - 0.01) < 0.0001)
            }
            let block = title[0].superview!
            precondition(block.frame.height == 52 && block.frame.width == viewport.width)
        }
    }

    private static func collectionLinkText() {
        let content = NavigationStack {
            List([1, 2], id: \.self) { value in
                NavigationLink(value: value) {
                    VStack(alignment: .leading) {
                        Text("Tree \(value)").font(.title)
                        Text("Detail").font(.caption)
                    }
                    .padding()
                    .frame(maxWidth: .infinity, maxHeight: 60, alignment: .leading)
                }
            }
            .navigationDestination(for: Int.self) { _ in EmptyView() }
            .navigationTitle("Trees")
            .refreshable {}
        }
        func images(_ layer: CALayer) -> [CGImage] {
            (layer.contents as? CGImage).map { [$0] } ?? (layer.sublayers ?? []).flatMap(images)
        }
        func rowBackings(_ view: UIView) -> [UIView] {
            let own = type(of: view) == UIView.self && view.backgroundColor == .white && view.bounds.height == 90 ? [view] : []
            return own + view.subviews.flatMap(rowBackings)
        }
        mounted(content) { host, _ in
            let scroll = descendants(host.view, of: UIScrollView.self).first!
            let backings = rowBackings(scroll)
            precondition(backings.count == 2)
            for backing in backings {
                let row = backing.superview!.superview!
                precondition(backing.subviews.isEmpty)
                precondition(descendants(row, of: UIImageView.self).isEmpty)
            }
            let first = backings[0].convert(backings[0].bounds, to: host.view)
            let second = backings[1].convert(backings[1].bounds, to: host.view)
            precondition(first.width == scroll.bounds.width - 32 && second.width == first.width)
            precondition(first.minX == second.minX && second.minY == first.maxY)
            let separators = scroll.subviews.filter { $0.bounds.height == 1 && $0.backgroundColor != nil }
            precondition(separators.count == 1)
            precondition(type(of: separators[0]) != UIView.self)
            precondition(separators[0].frame == CGRect(x: 48, y: 89, width: scroll.bounds.width - 80, height: 1),
                         "The row separator starts at the padded text's leading edge")
            let bar = descendants(host.view, of: UINavigationBar.self).first!
            let barFrame = bar.convert(bar.bounds, to: host.view)
            precondition(first.minY == barFrame.maxY)
            let refreshLabels = descendants(bar, of: UILabel.self).filter { $0.font.pointSize == 12 }
            precondition(refreshLabels.count == 1 && refreshLabels[0].text == nil && refreshLabels[0].bounds.height == 0)
            let status = refreshLabels[0].convert(refreshLabels[0].bounds, to: host.view)
            precondition(abs(status.minY - barFrame.minY - 54 - 146.0 / 3) < 0.00001)
            precondition(status.minX == barFrame.minX + 10 && status.width == barFrame.width - 20)
            let rowImages = backings.map { images($0.superview!.superview!.layer) }
            // Beside its two texts a linked row paints its disclosure mark, 7 by 12 points.
            let scale = host.view.window!.screen.scale
            func isMark(_ image: CGImage) -> Bool {
                image.width == Int(7 * scale) && image.height == Int(12 * scale)
            }
            precondition(rowImages.allSatisfy { $0.count == 3 && $0.filter(isMark).count == 1 },
                         "Each linked row must paint both texts and one disclosure mark")
            let marks = rowImages.flatMap { $0.filter(isMark) }
            let drawn = rowImages.flatMap { $0.filter { !isMark($0) } }
            let titles = descendants(scroll, of: UILabel.self).filter { $0.font.pointSize == 34 && $0.text == "Trees" }
            precondition(titles.count == 1)
            let titleImage = titles[0].layer.contents as! CGImage
            let allImages = images(scroll.layer)
            precondition(allImages.count == 7 && allImages.contains { $0 === titleImage },
                         "The scroll view must paint the four row texts, the two marks and the large title")
            precondition((drawn + marks + [titleImage]).allSatisfy { image in
                guard let bytes = image.dataProvider?.data as Data? else { return false }
                return bytes.contains { $0 != 0 }
            }, "Each image must contain painted pixels")
            precondition(drawn[0].dataProvider!.data != drawn[2].dataProvider!.data)
            precondition(drawn[1].dataProvider!.data == drawn[3].dataProvider!.data, "caption sizes: \(drawn[1].width)x\(drawn[1].height), \(drawn[3].width)x\(drawn[3].height)")
        }
        mounted(List {
            HStack {
                Spacer().frame(width: 45)
                Color.red.frame(width: 40, height: 25)
            }
            Color.red.frame(width: 40, height: 25)
        }) { host, _ in
            let scroll = descendants(host.view, of: UIScrollView.self).first!
            let separators = scroll.subviews.filter { $0.bounds.height == 1 && $0.backgroundColor != nil }
            precondition(separators.count == 1)
            precondition(separators[0].frame.minX == 32 && separators[0].frame.maxX == scroll.bounds.width - 32,
                         "A row without text retains its default separator insets")
        }
    }

    private static func switchFillTransitions() {
        func content(_ on: Bool) -> some View { Toggle(isOn: .constant(on)) { Text("Sound") } }
        for initialOn in [false, true] {
            mounted(content(initialOn)) { host, window in
                let initialControl = descendants(host.view, of: UISwitch.self).first!
                @MainActor func fill(expectedOn: Bool) -> UIImageView {
                    let control = descendants(host.view, of: UISwitch.self).first!
                    precondition(control === initialControl && control.isOn == expectedOn)
                    let images = descendants(control, of: UIImageView.self)
                    let fill = images.first { $0.bounds.width > control.bounds.width }!
                    let expectedX = expectedOn ? CGFloat.zero : -9 * control.bounds.width
                    precondition(fill.frame == CGRect(x: expectedX, y: 0, width: 10 * control.bounds.width, height: 31))
                    precondition(fill.alpha == 1)
                    return fill
                }
                let initial = fill(expectedOn: initialOn)
                precondition(initial.isHidden)
                if initialOn {
                    let background = initial.superview!.backgroundColor!
                    var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
                    precondition(background.getRed(&red, green: &green, blue: &blue, alpha: &alpha))
                    precondition(abs(red - 52.0 / 255) < 0.00001 && abs(green - 199.0 / 255) < 0.00001 && abs(blue - 89.0 / 255) < 0.00001 && alpha == 1)
                } else {
                    precondition(initial.superview?.backgroundColor == nil)
                }
                host.rootView = content(!initialOn)
                window.layoutIfNeeded()
                let changed = fill(expectedOn: !initialOn)
                precondition(!changed.isHidden && changed.superview?.backgroundColor == nil)
                host.rootView = content(initialOn)
                window.layoutIfNeeded()
                let returned = fill(expectedOn: initialOn)
                precondition(!returned.isHidden && returned.superview?.backgroundColor == nil)
            }
        }
    }
}
