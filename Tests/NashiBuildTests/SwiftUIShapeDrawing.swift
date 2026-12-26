// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import UIKit
import CoreGraphics

private struct Frames: PreferenceKey {
    static let defaultValue: [String: CGRect] = [:]
    static func reduce(value: inout [String: CGRect], nextValue: () -> [String: CGRect]) {
        value.merge(nextValue(), uniquingKeysWith: { $1 })
    }
}

@MainActor private final class Journal {
    var frames: [String: CGRect] = [:]
    var change: (() -> Void)?
}

private extension View {
    func tile(_ name: String) -> some View {
        frame(width: 100, height: 60).background {
            GeometryReader { proxy in
                Color.clear.preference(key: Frames.self, value: [name: proxy.frame(in: .global)])
            }
        }
    }
}

/// Two nested squares wound the same way.
private struct Nested: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.addRect(rect.insetBy(dx: 10, dy: 5))
        path.addRect(rect.insetBy(dx: 30, dy: 20))
        return path
    }
}

/// A right angle whose corner is at the upper right of the middle of the frame.
private struct Corner: Shape {
    func path(in rect: CGRect) -> Path { Path("20 20 m 60 20 l 60 50 l") ?? Path() }
}

private struct Line: Shape {
    var y: CGFloat = 30
    func path(in rect: CGRect) -> Path { Path("20 \(y) m 80 \(y) l") ?? Path() }
}

private let red = UIColor(red: 1, green: 0, blue: 0, alpha: 1)
private let blue = UIColor(red: 0, green: 0, blue: 1, alpha: 1)
private let dynamic = UIColor { $0.userInterfaceStyle == .dark ? blue : red }

private struct OtherStyle: ShapeStyle {}

private typealias Pixel = [UInt8]
private let ink: Pixel = [255, 0, 0, 255]
private let other: Pixel = [0, 0, 255, 255]
private let clear: Pixel = [0, 0, 0, 0]

@main @MainActor struct ShapeDrawing {
    /// Runs the one section or input named, so that each process stays short.
    static func main() {
        switch CommandLine.arguments.dropFirst().first {
        case "fills": fills()
        case "strokes": strokes()
        case "composition": composition()
        case "wide-curves": wideCurves()
        case "buttons": buttons()
        case "tinted-text": tintedText()
        case "styles": styles()
        case "semantic": semantic()
        case "updates": updates()
        case "mirroring": mirroring()
        case "tints": tints()
        case "unbounded-outlines": unboundedOutlines()
        case "pixel-corners": pixelCorners()
        case let input?: stops(input)
        case nil: preconditionFailure("name a section or an input")
        }
    }

    private static func fills() {
        let tiles = VStack(spacing: 4) {
            Nested().fill(Color(red), style: FillStyle()).tile("winding")
            Nested().fill(Color(red), style: FillStyle(eoFill: true)).tile("evenOdd")
            Rectangle().inset(by: 10).fill(Color(red)).tile("inset")
            RoundedRectangle(cornerRadius: 25, style: .circular).fill(Color(red)).tile("rounded")
            RoundedRectangle(cornerRadius: 25, style: .circular).inset(by: 10).fill(Color(red)).tile("roundedInset")
            Path(CGRect(x: 10, y: 10, width: 20, height: 20)).fill(Color(red)).tile("path")
            Nested().tile("foreground")
        }
        mounted(tiles) { pixel, _ in
            expect(pixel("winding", 50, 30), ink, "nonzero fill covers the inner square")
            expect(pixel("winding", 20, 30), ink, "nonzero fill covers the ring")
            expect(pixel("winding", 5, 30), clear, "fill stays inside the path")
            expect(pixel("evenOdd", 50, 30), clear, "even-odd fill leaves the inner square")
            expect(pixel("evenOdd", 20, 30), ink, "even-odd fill covers the ring")
            expect(pixel("inset", 5, 30), clear, "inset rectangle margin")
            expect(pixel("inset", 50, 30), ink, "inset rectangle")
            expect(pixel("rounded", 3, 3), clear, "rounded corner")
            expect(pixel("rounded", 50, 3), ink, "rounded top edge")
            expect(pixel("roundedInset", 50, 5), clear, "rounded inset margin")
            expect(pixel("roundedInset", 13, 13), clear, "rounded inset corner")
            expect(pixel("roundedInset", 50, 30), ink, "rounded inset middle")
            expect(pixel("path", 20, 20), ink, "a path's own coordinates")
            expect(pixel("path", 50, 30), clear, "outside a path")
            expect(pixel("foreground", 20, 30), [0, 0, 0, 255], "the foreground color fills by default")
        }
    }

    private static func strokes() {
        func line(_ style: StrokeStyle) -> some View { Line().stroke(Color(red), style: style) }
        func corner(_ join: CGLineJoin, limit: CGFloat = 10) -> some View {
            Corner().stroke(Color(red), style: StrokeStyle(lineWidth: 24, lineJoin: join, miterLimit: limit))
        }
        let tiles = VStack(spacing: 4) {
            line(StrokeStyle(lineWidth: 12)).tile("butt")
            line(StrokeStyle(lineWidth: 12, lineCap: .round)).tile("round")
            line(StrokeStyle(lineWidth: 12, lineCap: .square)).tile("square")
            line(StrokeStyle(lineWidth: 24, lineCap: .round)).tile("wideRound")
            line(StrokeStyle(lineWidth: 24, lineCap: .square)).tile("wideSquare")
            line(StrokeStyle(lineWidth: 12, dash: [10, 8])).tile("dash")
            line(StrokeStyle(lineWidth: 12, dash: [10, 8], dashPhase: 10)).tile("phase")
            corner(.miter).tile("miter")
            corner(.miter, limit: 1).tile("limited")
            corner(.round).tile("roundJoin")
            corner(.bevel).tile("bevel")
            Rectangle().stroke(Color(red), style: StrokeStyle(lineWidth: 8)).tile("outline")
            line(StrokeStyle(lineWidth: 0)).tile("none")
        }
        mounted(tiles) { pixel, _ in
            expect(pixel("butt", 50, 26), ink, "within half the width")
            expect(pixel("butt", 50, 21), clear, "beyond half the width")
            expect(pixel("butt", 17, 30), clear, "butt cap stops at the end")
            expect(pixel("round", 16, 30), ink, "round cap")
            expect(pixel("square", 16, 30), ink, "square cap")
            expect(pixel("wideRound", 9, 19), clear, "round cap corner")
            expect(pixel("wideSquare", 10, 20), ink, "square cap corner")
            expect(pixel("dash", 25, 30), ink, "first dash")
            expect(pixel("dash", 34, 30), clear, "first gap")
            expect(pixel("phase", 24, 30), clear, "the phase starts in the gap")
            expect(pixel("phase", 33, 30), ink, "the dash after the phase")
            expect(pixel("miter", 70, 9), ink, "miter join")
            expect(pixel("limited", 70, 9), clear, "miter limit bevels")
            expect(pixel("roundJoin", 67, 12), ink, "round join")
            expect(pixel("roundJoin", 70, 9), clear, "round join corner")
            expect(pixel("bevel", 67, 12), clear, "bevel join")
            expect(pixel("bevel", 62, 18), ink, "bevel join inside")
            expect(pixel("outline", 1, 30), ink, "stroke inside the frame")
            expect(pixel("outline", -2, 30), ink, "stroke outside the frame")
            expect(pixel("outline", 50, 30), clear, "stroke leaves the inside")
            expect(pixel("none", 50, 30), clear, "a zero width draws nothing")
        }
    }

    private static func composition() {
        let square = Path(CGRect(x: 10, y: 10, width: 40, height: 40))
        let tiles = VStack(spacing: 4) {
            ZStack {
                Color(blue)
                Nested().fill(Color(red), style: FillStyle(eoFill: true))
            }.tile("stack")
            Nested().fill(Color(red), style: FillStyle(eoFill: true)).background { Color(blue) }.tile("background")
            Color(blue).overlay(Nested().fill(Color(red), style: FillStyle(eoFill: true))).tile("overlay")
            square.fill(Color(red)).background(alignment: .center) { square.fill(Color(blue)) }.tile("behind")
            RoundedRectangle(cornerRadius: 8).fill(Color(red)).opacity(0.5).tile("faded")
            square.fill(Color(red)).frame(width: 60, height: 60).tile("framed")
        }
        mounted(tiles) { pixel, _ in
            for name in ["stack", "background", "overlay"] {
                expect(pixel(name, 20, 30), ink, name + " shape")
                expect(pixel(name, 50, 30), other, name + " behind the hole")
            }
            expect(pixel("behind", 30, 30), ink, "the content is over its background")
            let faded = pixel("faded", 50, 30)
            precondition((126...129).contains(faded[3]) && faded[0] == faded[3] && faded[1] == 0, "opacity \(faded)")
            expect(pixel("framed", 40, 30), ink, "a frame moves the path's origin")
            expect(pixel("framed", 25, 30), clear, "left of the framed path")
        }
    }

    /// A wide stroke of many short segments, more than the rasterizer takes at once.
    private static func wideCurves() {
        let tile = RoundedRectangle(cornerRadius: 24).stroke(Color(red), style: StrokeStyle(lineWidth: 24)).tile("curves")
        mounted(tile) { pixel, _ in
            expect(pixel("curves", 0, 30), ink, "left side of a wide continuous outline")
            expect(pixel("curves", 50, 0), ink, "top of a wide continuous outline")
            expect(pixel("curves", 50, 30), clear, "inside a wide continuous outline")
        }
    }

    private static func buttons() {
        let tiles = VStack(spacing: 4) {
            Button(action: {}) { Nested() }.tile("label")
            Button(action: {}) { Nested().fill(Color(red)) }.tile("filled")
            Button(action: {}) { Nested() }.disabled(true).tile("disabled")
            Button(action: {}) { Nested() }.tint(Color(red)).tile("tinted")
            Button(action: {}) { Nested() }.tint(Color(red)).tint(nil).tile("outer")
            Button(action: {}) { Nested() }.tint(nil).tint(Color(red)).tile("reset")
            Nested().tint(Color(red)).tile("plain")
        }
        mounted(tiles) { pixel, _ in
            expect(pixel("label", 20, 30), [0, 136, 255, 255], "an unpainted shape takes the tint")
            expect(pixel("filled", 20, 30), ink, "a fill keeps its color")
            // The tertiary label color, premultiplied (SwiftUI/Gradients/button_label_foreground).
            expect(pixel("disabled", 20, 30), [18, 18, 20, 76], "a disabled button does not tint")
            expect(pixel("tinted", 20, 30), ink, "the button's tint")
            expect(pixel("outer", 20, 30), ink, "the inner tint wins over nil outside it")
            expect(pixel("reset", 20, 30), [0, 136, 255, 255], "nil inside restores the accent")
            expect(pixel("plain", 20, 30), [0, 0, 0, 255], "a tint leaves a plain shape")
        }
    }

    /// A button's title takes the button's tint (SwiftUI/Buttons/bordered_tinted).
    private static func tintedText() {
        let tile = Button(action: {}) { Text("MMM") }.tint(Color(red)).tile("t")
        mounted(tile) { pixel, _ in
            let inked = (0..<60).flatMap { y in (0..<100).map { x in pixel("t", x, y) } }.filter { $0[3] > 0 }
            precondition(inked.count > 8, "the title is drawn: \(inked.count)")
            precondition(inked.allSatisfy { $0[0] > 0 && $0[1] == 0 && $0[2] == 0 }, "the title takes the tint")
        }
    }

    /// The semantic red paints a fill and a button's tint as the system's red does, in either style.
    private static func semantic() {
        let tiles = VStack(spacing: 4) {
            Nested().fill(Color.red).tile("fill")
            Button(action: {}) { Nested() }.tint(Color.red).tile("tint")
            Nested().fill(Color(UIColor.systemRed)).tile("system")
            Nested().fill(Color.red).environment(\.colorScheme, .dark).tile("darkFill")
            Nested().fill(Color(UIColor.systemRed)).environment(\.colorScheme, .dark).tile("darkSystem")
        }
        mounted(tiles) { pixel, _ in
            let system = pixel("system", 20, 30), dark = pixel("darkSystem", 20, 30)
            precondition(system[0] > 200 && system[2] < 100 && system[3] == 255, "the system's red: \(system)")
            precondition(dark != system, "the system's red follows the style: \(dark)")
            expect(pixel("fill", 20, 30), system, "a semantic fill")
            expect(pixel("tint", 20, 30), system, "a semantic tint")
            expect(pixel("darkFill", 20, 30), dark, "a semantic fill in the dark")
        }
    }

    private static func styles() {
        let tiles = VStack(spacing: 4) {
            Nested().fill(Color(dynamic)).tile("light")
            Nested().fill(Color(dynamic)).environment(\.colorScheme, .dark).tile("dark")
            Rectangle().fill(Color(dynamic)).environment(\.colorScheme, .dark).tile("darkRectangle")
            Nested().stroke(Color(dynamic), style: StrokeStyle(lineWidth: 6)).environment(\.colorScheme, .dark).tile("darkStroke")
            Nested().environment(\.colorScheme, .dark).tile("darkForeground")
        }
        mounted(tiles) { pixel, _ in
            expect(pixel("light", 20, 30), ink, "light color")
            expect(pixel("dark", 20, 30), other, "dark color")
            expect(pixel("darkRectangle", 20, 30), other, "dark rectangle")
            expect(pixel("darkStroke", 10, 30), other, "dark stroke")
            expect(pixel("darkForeground", 20, 30), [255, 255, 255, 255], "dark foreground")
        }
    }

    private struct Stateful: View {
        let journal: Journal
        @State var changed = false
        var body: some View {
            journal.change = { changed = true }
            return VStack(spacing: 4) {
                Line(y: changed ? 45 : 15).stroke(Color(red), style: StrokeStyle(lineWidth: 8)).tile("shape")
                Nested().fill(Color(changed ? blue : red)).tile("color")
                Nested().fill(Color(red), style: FillStyle(eoFill: changed)).tile("rule")
            }
        }
    }

    private static func updates() {
        let journal = Journal()
        mounted(Stateful(journal: journal), journal: journal) { pixel, settle in
            expect(pixel("shape", 50, 15), ink, "initial shape")
            expect(pixel("color", 20, 30), ink, "initial color")
            expect(pixel("rule", 50, 30), ink, "initial fill rule")
            journal.change!()
            settle()
            expect(pixel("shape", 50, 15), clear, "the old shape is gone")
            expect(pixel("shape", 50, 45), ink, "changed shape")
            expect(pixel("color", 20, 30), other, "changed color")
            expect(pixel("rule", 50, 30), clear, "changed fill rule")
        }
    }

    private static func mirroring() {
        let tile = Path(CGRect(x: 10, y: 10, width: 20, height: 20)).fill(Color(red)).tile("path")
            .environment(\.layoutDirection, .rightToLeft)
        mounted(tile) { pixel, _ in
            expect(pixel("path", 80, 20), ink, "mirrored right to left")
            expect(pixel("path", 20, 20), clear, "not at the unmirrored place")
        }
    }

    /// Views a tint reaches, which the target once could not draw (docs/spec/SwiftUI/Tint.md).
    private static func tints() {
        let tiles = VStack(spacing: 4) {
            Button(action: {}) { Nested() }.tint(Color.red).tile("systemRed")
            Button(action: {}) { Text("MMMM") }.tint(Color(red)).tile("text")
            ProgressView().tint(Color(red)).tile("progress")
            ProgressView().controlSize(.large).tint(Color(red)).tile("largeProgress")
            Nested().tile("search").searchable(text: .constant("")).tint(Color(red))
            Button(action: {}) { Nested().foregroundStyle(Color(red)) }.tint(Color(blue)).tile("styled")
            Button(action: {}) { Nested().foregroundStyle(.secondary).foregroundStyle(Color(red)) }.tile("level")
        }
        mounted(tiles) { pixel, _ in
            expect(pixel("systemRed", 20, 30), [255, 56, 60, 255], "Color.red as a tint is the system's red")
            expect(pixel("styled", 20, 30), ink, "a shape's own style wins in a button's label")
            // Half the red, not premultiplied away: the tile has no ground of its own.
            let level = pixel("level", 20, 30)
            precondition(level[1] == 0 && level[2] == 0 && (126...129).contains(level[0]) && (126...129).contains(level[3]),
                         "a level of a color in a button's label: \(level)")
            func reddened(_ name: String) -> Bool {
                (0..<60).contains { y in
                    (0..<100).contains { x in
                        let found = pixel(name, x, y)
                        return found[0] == 255 && found[1] < 160 && found[2] < 160 && found[3] == 255
                    }
                }
            }
            precondition(reddened("text"), "a button's text takes the tint")
            // A spoke is too small for a whole pixel here: its red hue is what tells the tint from the gray.
            precondition((0..<60).contains { y in
                (0..<100).contains { x in Int(pixel("progress", x, y)[0]) - Int(pixel("progress", x, y)[1]) > 40 }
            }, "a spinner takes the tint")
            // A large spinner is 37 points, so its spokes reach farther than the 20 of a regular one.
            let tintedColumns = (0..<100).filter { x in
                (0..<60).contains { y in Int(pixel("largeProgress", x, y)[0]) - Int(pixel("largeProgress", x, y)[1]) > 40 }
            }
            precondition((29...37).contains((tintedColumns.last ?? 0) - (tintedColumns.first ?? 0) + 1),
                         "a large spinner's size: \(tintedColumns)")
            expect(pixel("search", 20, 30), [0, 0, 0, 255], "a tint leaves a searchable shape")
        }
        // The tint colors the selected tab's item, a system image of the older form too, and no other.
        let tabs = TabView {
            Color.white.tabItem { Image(systemName: "heart.fill") }
            Color.white.tabItem { Image(systemName: "star.fill") }
        }.tint(Color(red))
        let tabWindow = UIWindow(frame: UIScreen.main.bounds)
        tabWindow.rootViewController = UIHostingController(rootView: tabs)
        tabWindow.makeKeyAndVisible()
        waitForDeferredWork(tabWindow)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.preferredRange = .standard
        let picture = UIGraphicsImageRenderer(size: tabWindow.bounds.size, format: format).image { _ in
            _ = tabWindow.drawHierarchy(in: tabWindow.bounds, afterScreenUpdates: true)
        }
        let width = Int(tabWindow.bounds.width), height = Int(tabWindow.bounds.height)
        let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
                                space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        context.draw(picture.cgImage!, in: CGRect(x: 0, y: 0, width: width, height: height))
        let bytes = context.data!.assumingMemoryBound(to: UInt8.self)
        // Red and dark pixels in the two halves of the bottom 100 rows, one item in each.
        var reds = [0, 0], darks = [0, 0]
        for y in (height - 100)..<height {
            for x in 0..<width {
                let at = (y * width + x) * 4, half = x < width / 2 ? 0 : 1
                if bytes[at] > 200 && bytes[at + 1] < 80 && bytes[at + 2] < 80 { reds[half] += 1 }
                if bytes[at] < 60 && bytes[at + 1] < 60 && bytes[at + 2] < 60 { darks[half] += 1 }
            }
        }
        precondition(reds[0] > 50 && reds[1] == 0 && darks[1] > 50, "a tab view's tint: \(reds) red, \(darks) dark")
        tabWindow.isHidden = true
        tabWindow.rootViewController = nil
        for view in [AnyView(NavigationStack { Nested() }.tint(Color(red))),
                     AnyView(NavigationView { Nested() }.tint(Color(red)))] {
            let host = UIHostingController(rootView: view)
            let window = UIWindow(frame: UIScreen.main.bounds)
            window.rootViewController = host
            window.makeKeyAndVisible()
            window.layoutIfNeeded()
            var views: [UIView] = [host.view]
            var bars: [UINavigationBar] = []
            var controllers: [UIViewController] = [host]
            while let next = views.popLast() {
                views += next.subviews
                if let bar = next as? UINavigationBar { bars.append(bar) }
            }
            // A stack without a bar still carries the tint on its controller's view.
            while let next = controllers.popLast() {
                controllers += next.children
                if let navigation = next as? UINavigationController {
                    precondition(navigation.view.tintColor == red, "a stack carries the tint: \(navigation.view.tintColor!)")
                    bars.append(navigation.navigationBar)
                }
            }
            precondition(!bars.isEmpty && bars.allSatisfy { $0.superview == nil || $0.tintColor == red },
                         "a stack's bar takes the tint")
            window.isHidden = true
            window.rootViewController = nil
        }
    }

    /// `stroke(style:)` of input that is not finite (SwiftUI/ShapeKinds, U14).
    private static func unboundedOutlines() {
        let style = StrokeStyle(lineWidth: 10)
        let finite = CGRect(x: 5, y: 7, width: 100, height: 60)
        func points(_ path: Path) -> [CGPoint] {
            var all: [CGPoint] = []
            path.forEach {
                switch $0 {
                case .move(let p), .line(let p): all.append(p)
                case .quadCurve(let p, let c): all += [p, c]
                case .curve(let p, let a, let b): all += [p, a, b]
                case .closeSubpath: break
                }
            }
            return all
        }
        for bad in [CGFloat.nan, .infinity] {
            for (name, path) in [
                ("point", Circle().stroke(style: style).path(in: CGRect(x: bad, y: 7, width: 100, height: 60))),
                ("size", Circle().stroke(style: style).path(in: CGRect(x: 5, y: 7, width: bad, height: 60))),
                ("width", Circle().stroke(style: StrokeStyle(lineWidth: bad)).path(in: finite)),
                ("dashed width", Circle().stroke(style: StrokeStyle(lineWidth: bad, dash: [4])).path(in: finite)),
            ] {
                precondition(path.isEmpty, "\(name) \(bad) has an outline: \(path)")
            }
            // A pattern or a phase that is not finite dashes nothing, and a miter limit still strokes.
            let solid = Circle().stroke(style: style).path(in: finite)
            precondition(!solid.isEmpty, "a finite stroke has an outline")
            for dashed in [StrokeStyle(lineWidth: 10, dash: [bad]), StrokeStyle(lineWidth: 10, dash: [bad, 5]),
                           StrokeStyle(lineWidth: 10, dash: [4], dashPhase: bad)] {
                precondition(Circle().stroke(style: dashed).path(in: finite) == solid, "dashes \(bad)")
            }
            let limited = Rectangle().stroke(style: StrokeStyle(lineWidth: 10, miterLimit: bad)).path(in: finite)
            precondition(!limited.isEmpty && points(limited).allSatisfy { $0.x.isFinite && $0.y.isFinite },
                         "miter limit \(bad)")
        }
        let notANumber = UnevenRoundedRectangle(topLeadingRadius: .nan, style: .circular).stroke(style: style)
        precondition(notANumber.path(in: finite).isEmpty, "a NaN radius has an outline")
        let limitless = UnevenRoundedRectangle(topLeadingRadius: .infinity, style: .circular).stroke(style: style).path(in: finite)
        precondition(limitless.boundingRect == CGRect(x: 0, y: 2, width: 110, height: 70), "\(limitless.boundingRect)")
        precondition(points(limitless).allSatisfy { $0.x.isFinite && $0.y.isFinite }, "an infinite radius is limited")

        // As views, under both kinds of fill, they end no process and paint nothing.
        let tiles = VStack(spacing: 4) {
            Circle().stroke(style: StrokeStyle(lineWidth: .nan)).fill(Color(red)).tile("nanWidth")
            Circle().stroke(style: StrokeStyle(lineWidth: .infinity)).tile("infiniteWidth")
            notANumber.fill(Color(red)).tile("nanRadius")
            UnevenRoundedRectangle(topLeadingRadius: .nan).stroke(style: StrokeStyle(lineWidth: 40)).tile("widePen")
            Circle().stroke(style: StrokeStyle(lineWidth: 40, miterLimit: .nan, dash: [.nan])).fill(Color(red)).tile("solid")
        }
        mounted(tiles) { pixel, _ in
            for name in ["nanWidth", "infiniteWidth", "nanRadius", "widePen"] {
                for (x, y) in [(50, 30), (50, 1), (20, 30), (80, 30)] {
                    expect(pixel(name, x, y), clear, name)
                }
            }
            expect(pixel("solid", 50, 1), ink, "dashes that are not numbers are none")
        }
    }

    /// A shape covers the pixels between its frame's corners, each rounded to the nearest one (Layout D2).
    private static func pixelCorners() {
        // From pixel 30.6 to 271.27 at three pixels a point: 31 to 271, though the side alone rounds to 241.
        let side: CGFloat = 722.0 / 9
        precondition(UIScreen.main.scale == 3, "the pixels below are those of scale 3")
        struct Measured: Shape {
            let report: @Sendable (CGSize) -> Void
            func path(in rect: CGRect) -> Path {
                report(rect.size)
                return Path(ellipseIn: rect)
            }
        }
        final class Sizes: @unchecked Sendable { var all: [CGSize] = [] }
        let reported = Sizes()
        for (name, shape) in [("rectangle", AnyView(Rectangle().fill(Color(red)))),
                              ("ellipse", AnyView(Measured { reported.all.append($0) }.fill(Color(red))))] {
            let root = shape.frame(width: side, height: side).padding(.leading, 10.2).padding(.top, 10.2)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading).ignoresSafeArea()
            let host = UIHostingController(rootView: root)
            let window = UIWindow(frame: UIScreen.main.bounds)
            window.rootViewController = host
            window.makeKeyAndVisible()
            defer { window.isHidden = true; window.rootViewController = nil }
            host.view.backgroundColor = .clear
            window.layoutIfNeeded()
            RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.05))
            window.layoutIfNeeded()
            let format = UIGraphicsImageRendererFormat()
            format.scale = 3
            format.opaque = false
            format.preferredRange = .standard
            let image = UIGraphicsImageRenderer(size: host.view.bounds.size, format: format).image { _ in
                _ = host.view.drawHierarchy(in: host.view.bounds, afterScreenUpdates: true)
            }
            let width = Int(window.bounds.width * 3), height = Int(window.bounds.height * 3)
            let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
                                    space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
            context.setBlendMode(.copy)
            context.draw(image.cgImage!, in: CGRect(x: 0, y: 0, width: width, height: height))
            let bytes = context.data!.assumingMemoryBound(to: UInt8.self)
            func painted(_ x: Int, _ y: Int) -> Bool { bytes[(y * width + x) * 4 + 3] > 127 }
            let rows = (0..<400).filter { painted(151, $0) }, columns = (0..<400).filter { painted($0, 151) }
            precondition(rows == Array(31..<271), "\(name) rows \(rows.first ?? -1) to \(rows.last ?? -1)")
            precondition(columns == Array(31..<271), "\(name) columns \(columns.first ?? -1) to \(columns.last ?? -1)")
            withExtendedLifetime(context) {}
        }
        let sizes = reported.all
        precondition(!sizes.isEmpty && sizes.allSatisfy { $0 == CGSize(width: 80, height: 80) }, "path(in:) got \(sizes)")
    }

    /// Mounts a view that the target cannot draw; the process is expected to end.
    private static func stops(_ input: String) {
        func stroke(_ width: CGFloat, limit: CGFloat = 10) -> AnyView {
            AnyView(Line().stroke(Color(red), style: StrokeStyle(lineWidth: width, miterLimit: limit)).tile("t"))
        }
        let view: AnyView = switch input {
        case "negative-width": stroke(-1)
        case "nan-width": stroke(.nan)
        case "infinite-width": stroke(.infinity)
        case "nan-limit": stroke(2, limit: .nan)
        case "nan-path": AnyView(Path(CGRect(x: 0, y: CGFloat.nan, width: 10, height: 10)).fill(Color(red)).tile("t"))
        case "other-style": AnyView(Nested().fill(OtherStyle()).tile("t"))
        case "styled-link": AnyView(NavigationStack { List { NavigationLink("a") { Nested() } }.buttonStyle(.bordered) })
        case "destructive-bar-title": AnyView(NavigationStack { Nested().toolbar { ToolbarItem { Button("a", role: .destructive) {} } } })
        default: preconditionFailure("unknown input " + input)
        }
        mounted(view) { _, _ in }
    }

    private static func expect(_ pixel: Pixel, _ expected: Pixel, _ message: String) {
        precondition(pixel == expected, "\(message): \(pixel)")
    }

    private static func mounted<V: View>(_ root: V, journal: Journal = Journal(),
                                         check: (_ pixel: (String, Int, Int) -> Pixel, _ settle: () -> Void) -> Void) {
        let host = UIHostingController(rootView: root.onPreferenceChange(Frames.self) { journal.frames = $0 })
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.rootViewController = host
        window.makeKeyAndVisible()
        defer { window.isHidden = true; window.rootViewController = nil; journal.change = nil }
        var bytes: [UInt8] = []
        let width = Int(window.bounds.width), height = Int(window.bounds.height)
        func render() {
            waitForDeferredWork(window)
            let format = UIGraphicsImageRendererFormat()
            format.scale = 1
            format.opaque = false
            format.preferredRange = .standard
            let image = UIGraphicsImageRenderer(size: host.view.bounds.size, format: format).image { _ in
                _ = host.view.drawHierarchy(in: host.view.bounds, afterScreenUpdates: true)
            }
            let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
                                    space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
            context.setBlendMode(.copy)
            context.draw(image.cgImage!, in: CGRect(x: 0, y: 0, width: width, height: height))
            bytes = Array(UnsafeBufferPointer(start: context.data!.assumingMemoryBound(to: UInt8.self),
                                              count: width * height * 4))
            withExtendedLifetime(context) {}
        }
        render()
        // The hosting view's own background is not part of the drawing.
        host.view.backgroundColor = .clear
        render()
        check({ name, x, y in
            let frame = journal.frames[name]!
            let offset = ((Int(frame.minY) + y) * width + Int(frame.minX) + x) * 4
            return Array(bytes[offset..<offset + 4])
        }, render)
    }
}
