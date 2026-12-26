// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import UIKit
import CoreGraphics

private struct Frames: PreferenceKey {
    static let defaultValue: [String: CGRect] = [:]
    static func reduce(value: inout [String: CGRect], nextValue: () -> [String: CGRect]) {
        value.merge(nextValue(), uniquingKeysWith: { _, new in new })
    }
}

@MainActor private final class Measurements {
    var frames: [String: CGRect] = [:]
}

private extension View {
    func measured(_ key: String) -> some View {
        background {
            GeometryReader { proxy in
                Color.clear.preference(key: Frames.self, value: [key: proxy.frame(in: .global)])
            }
        }
    }
}

private struct Screen {
    let frames: [String: CGRect]
    let pixels: [UInt8]
    let width: Int

    /// The color at a point, read from the pixels drawn at scale 3.
    func color(_ x: CGFloat, _ y: CGFloat) -> [Int] { pixel(Int(x * 3), Int(y * 3)) }

    private func pixel(_ x: Int, _ y: Int) -> [Int] {
        (0..<3).map { Int(pixels[(y * width + x) * 4 + $0]) }
    }

    /// The pixel of a measured box that differs most from the screen's left edge beside it.
    func ink(_ key: String) -> [Int] {
        let frame = frames[key]!
        let background = color(2, frame.midY)
        var result = background
        func distance(_ color: [Int]) -> Int { zip(color, background).map { abs($0 - $1) }.reduce(0, +) }
        for y in Int(frame.minY * 3)..<Int(frame.maxY * 3) {
            for x in Int(frame.minX * 3)..<Int(frame.maxX * 3) where distance(pixel(x, y)) > distance(result) {
                result = pixel(x, y)
            }
        }
        return result
    }

    func background(beside key: String) -> [Int] { color(2, frames[key]!.midY) }
}

@main @MainActor struct ListHeaderText {
    static func main() {
        // The Python test runs these one at a time: the trapping ones end the process.
        switch CommandLine.arguments.dropFirst().first {
        case "system-size": _ = Font.system(size: .nan)
        case "system-design": systemDesigns()
        case "font-weight": mediumWeight()
        case "custom-weight": customWeight()
        case "label-segment":
            _ = screen(Picker("", selection: .constant(0)) { Label("Marsh", systemImage: "trash").tag(0) }
                .pickerStyle(.segmented))
        case nil: checks()
        default: preconditionFailure("unknown case")
        }
    }

    private static func checks() {
        for dark in [false, true] {
            defaults(.insetGrouped, dark: dark, background: dark ? [0, 0, 0] : [242, 242, 247],
                     header: dark ? [141, 141, 147] : [133, 133, 139], row: dark ? [28, 28, 30] : [255, 255, 255])
            defaults(.plain, dark: dark, background: dark ? [0, 0, 0] : [255, 255, 255],
                     header: dark ? [141, 141, 147] : [138, 138, 142], row: dark ? [0, 0, 0] : [255, 255, 255])
        }
        appFont()
        outsideList()
        appForeground()
        namedColors()
        secondaryOfColor()
        dynamicBackground()
        unpaintedShapes()
        // The target gives an app's own UISwitch no drawing in either style; laying it out is all.
        _ = drawsInDarkWindow(UISwitch(frame: .zero))
        let control = UIControl(frame: .zero)
        control.backgroundColor = .red
        precondition(drawsInDarkWindow(control), "An app's own control draws in a dark window")
        let bar = UINavigationBar(frame: .zero)
        bar.setItems([UINavigationItem(title: "Heron")], animated: false)
        precondition(drawsInDarkWindow(bar), "A navigation bar draws in a dark window")
        darkChrome()
        darkColors()
        wholePixelDivider()
    }

    /// A light divider laid out between pixels still covers one row of them.
    private static func wholePixelDivider() {
        // Centered in the screen's height, the line starts half way down a pixel.
        let result = screen(VStack { Divider().padding(4).measured("view") }, height: 240)
        let area = result.frames["view"]!
        let ground = result.background(beside: "view")
        let rows = stride(from: area.minY, to: area.maxY, by: 1.0 / 3).filter { result.color(area.midX, $0) != ground }
        precondition(rows.count == 1, "A light divider covers \(rows.count) rows of pixels")
    }

    /// The system's parts have dark colors under a dark window style (ADR-0301).
    private static func darkColors() {
        /// A pixel of the view at a place given by its measured frame.
        func sample<V: View>(_ view: V, dark: Bool = true, _ place: (CGRect) -> CGPoint) -> [Int] {
            let result = screen(VStack { view.frame(width: 300).measured("view") }, dark: dark, height: 240)
            let point = place(result.frames["view"]!)
            return result.color(point.x, point.y)
        }
        // The line is one pixel: the brightest pixel of the column around it is its color.
        let line = screen(VStack { Divider().padding(4).measured("view") }, dark: true, height: 240)
        let area = line.frames["view"]!
        let brightest = stride(from: area.minY, to: area.maxY, by: 1.0 / 3).map { line.color(area.midX, $0) }
            .max { $0[0] < $1[0] }!
        near(brightest, [50, 50, 53], "A dark divider")
        let toggle = { (value: Bool) in Toggle(isOn: .constant(value)) { Text("Marsh") } }
        near(sample(toggle(true)) { CGPoint(x: $0.maxX - 50, y: $0.midY) }, [48, 209, 88], "A dark switch that is on")
        near(sample(toggle(false)) { CGPoint(x: $0.maxX - 12, y: $0.midY) }, [70, 70, 73], "A dark switch that is off")
        near(sample(toggle(false)) { CGPoint(x: $0.maxX - 40, y: $0.midY) }, [255, 255, 255], "A dark switch's thumb")
        near(sample(Slider(value: .constant(0))) { CGPoint(x: $0.maxX - 30, y: $0.midY) }, [25, 25, 25],
             "A dark slider's track")
        near(sample(Slider(value: .constant(0.5))) { CGPoint(x: $0.midX, y: $0.midY) }, [255, 255, 255],
             "A dark slider's thumb")
        near(sample(Slider(value: .constant(0.5))) { CGPoint(x: $0.minX + 60, y: $0.midY) }, [0, 145, 255],
             "A dark slider's filled track")
        let picker = Picker("Marsh", selection: .constant(0)) {
            Text("MMM").tag(0)
            Text("MMM").tag(1)
        }.pickerStyle(.segmented)
        let selected = sample(picker) { CGPoint(x: $0.minX + 20, y: $0.midY) }
        near(selected, [90, 90, 95], "A dark picker's selected segment")
        let other = sample(picker) { CGPoint(x: $0.maxX - 20, y: $0.midY) }
        precondition(other != [0, 0, 0] && other != selected, "A dark picker's track: \(other)")
        let titles = screen(VStack { picker.frame(width: 300).measured("view") }, dark: true, height: 240)
        precondition(titles.ink("view") == [255, 255, 255], "A dark picker draws its titles")

        let bar = screen(NavigationStack {
            Color.clear.toolbar {
                ToolbarItem { Button(action: {}) { Text("Quail").measured("button") } }
            }
        }, dark: true)
        let button = bar.frames["button"]!
        near(bar.color(button.minX - 8, button.midY), [25, 25, 25], "The shape behind a dark bar button")

        // Hierarchical styles in a bar item are levels of the label color, not of the bar's own.
        for dark in [false, true] {
            let item = screen(NavigationStack {
                Color.clear.toolbar {
                    ToolbarItem {
                        // Side by side, within the shape's height: the three stand on the same ground.
                        HStack {
                            Text("MMM").measured("primary")
                            Text("MMM").foregroundStyle(.secondary).measured("secondary")
                            VStack { Text("MMM") }.foregroundStyle(.secondary).measured("container")
                        }
                    }
                }
            }, dark: dark)
            func level(_ key: String) -> Int {
                let frame = item.frames[key]!
                let values = stride(from: frame.minY, to: frame.maxY, by: 1.0 / 3).flatMap { y in
                    stride(from: frame.minX, to: frame.maxX, by: 1.0 / 3).map { item.color($0, y)[0] }
                }
                return dark ? values.max()! : values.min()!
            }
            let primary = level("primary"), secondary = level("secondary"), container = level("container")
            if dark {
                precondition(primary == 243 && secondary < primary && container == secondary,
                             "Levels in a dark bar: \(primary) \(secondary) \(container)")
            } else {
                precondition(primary < secondary && container == secondary,
                             "Levels in a light bar: \(primary) \(secondary) \(container)")
            }
        }

        let pushed = screen(NavigationStack(path: .constant([1])) {
            Color.clear.navigationDestination(for: Int.self) { _ in Color.clear }
        }, dark: true)
        precondition((0..<200).contains { pushed.color(22, CGFloat($0)) == [25, 25, 25] },
                     "The circle behind a dark back button")
        // The mark's box begins 29 points from the leading edge and is 16 wide.
        let mark = stride(from: CGFloat(30), to: 46, by: 1.0 / 3).contains { x in
            stride(from: CGFloat(0), to: 100, by: 1.0 / 3).contains { pushed.color(x, $0) == [244, 243, 244] }
        }
        precondition(mark, "A dark back button's mark")

        for dark in [false, true] {
            let search = screen(NavigationStack {
                Color.clear.searchable(text: .constant(""), prompt: Text("Find"))
            }, dark: dark)
            // A column through the field, right of its prompt, near the bottom of the screen.
            let column = (440..<640).map { search.color(300, CGFloat($0)) }
            if dark {
                precondition(column.contains([25, 25, 25]), "A dark search field has its fill")
                precondition(column.allSatisfy { $0[0] < 80 }, "No part of a dark search field stays light")
            } else {
                precondition(column.contains([251, 251, 255]), "A light search field keeps its fill")
            }
        }
    }

    private static func screen<V: View>(_ root: V, dark: Bool = false, height: CGFloat = 640) -> Screen {
        let read = Measurements()
        let host = UIHostingController(rootView: root.onPreferenceChange(Frames.self) { read.frames = $0 })
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 402, height: height))
        window.overrideUserInterfaceStyle = dark ? .dark : .light
        window.rootViewController = host
        window.makeKeyAndVisible()
        defer { window.isHidden = true; window.rootViewController = nil }
        window.layoutIfNeeded()
        let size = host.view.bounds.size
        let format = UIGraphicsImageRendererFormat()
        format.scale = 3
        let image = UIGraphicsImageRenderer(size: size, format: format).image { _ in
            _ = host.view.drawHierarchy(in: host.view.bounds, afterScreenUpdates: true)
        }
        let width = Int(size.width) * 3, height = Int(size.height) * 3
        var bytes = [UInt8](repeating: 0, count: width * height * 4)
        bytes.withUnsafeMutableBytes { buffer in
            let context = CGContext(data: buffer.baseAddress, width: width, height: height, bitsPerComponent: 8,
                                    bytesPerRow: width * 4, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
            context.draw(image.cgImage!, in: CGRect(x: 0, y: 0, width: width, height: height))
        }
        return Screen(frames: read.frames, pixels: bytes, width: width)
    }

    private static func near(_ left: [Int], _ right: [Int], _ message: String) {
        precondition(zip(left, right).allSatisfy { abs($0 - $1) <= 1 }, "\(message): \(left) is not \(right)")
    }

    private static func defaults<S: ListStyle>(_ style: S, dark: Bool, background: [Int], header: [Int], row: [Int]) {
        let title = "Marsh Quail"
        let result = screen(List {
            Section(title) {
                Text(verbatim: title).font(.headline).measured("headline")
                Text(verbatim: title).font(.body).measured("body")
            }
            Section {
                Color(UIColor.blue).frame(width: 10, height: 10)
            } header: {
                Text(verbatim: title).measured("header")
            }
        }.listStyle(style), dark: dark)
        let size = result.frames["header"]!.size
        precondition(size == result.frames["headline"]!.size, "A header's text has the headline font")
        precondition(size.width != result.frames["body"]!.width, "The comparison tells the two fonts apart")
        near(result.ink("header"), header, "A header's text color")
        near(result.background(beside: "header"), background, "The list's background")
        let body = result.frames["body"]!
        near(result.color(body.maxX + 40, body.midY), row, "A row's background")
        near(result.ink("body"), dark ? [255, 255, 255] : [0, 0, 0], "A row's text keeps the label color")
        if style is PlainListStyle {
            // The section's last row ends 15 points and a fraction below its text, on a line of one point.
            let bottom = body.maxY + (52 - body.height) / 2 - 0.5
            precondition(result.color(200, bottom) != row, "A plain section ends on a separator")
            precondition(result.color(8, bottom) == row && result.color(394, bottom) == row, "The separator is inset")
        }
    }

    private static func appFont() {
        let title = "Marsh Quail"
        let result = screen(List {
            Section {
                Text(verbatim: title).font(.title).measured("title")
            } header: {
                Text(verbatim: title).measured("inherited")
            }
            Section {
                Color(UIColor.blue).frame(width: 10, height: 10)
            } header: {
                Text(verbatim: title).font(.footnote).measured("own")
            }
            Section {
                Text(verbatim: title).font(.footnote).measured("footnote")
            }
        }.font(.title))
        precondition(result.frames["inherited"]!.size == result.frames["title"]!.size, "The app's inherited font wins")
        precondition(result.frames["own"]!.size == result.frames["footnote"]!.size, "The header text's own font wins")
    }

    /// A shape without a paint takes the label color of its color scheme, in a stack and in a list.
    private static func unpaintedShapes() {
        for dark in [false, true] {
            let color = dark ? [255, 255, 255] : [0, 0, 0]
            let shape = Rectangle().frame(width: 40, height: 20).measured("shape")
            near(screen(VStack { shape }, dark: dark).ink("shape"), color, "An unpainted shape in a stack")
            near(screen(List { shape }, dark: dark).ink("shape"), color, "An unpainted shape in a row")
        }
    }

    /// Lays out and renders a view in a window whose style is dark, and says whether it drew anything.
    private static func drawsInDarkWindow(_ view: UIView) -> Bool {
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 200, height: 100))
        window.overrideUserInterfaceStyle = .dark
        window.backgroundColor = .blue
        view.frame = CGRect(x: 0, y: 0, width: 200, height: 44)
        window.addSubview(view)
        window.isHidden = false
        defer { window.isHidden = true }
        window.layoutIfNeeded()
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let image = UIGraphicsImageRenderer(size: window.bounds.size, format: format).image { _ in
            _ = window.drawHierarchy(in: window.bounds, afterScreenUpdates: true)
        }
        var bytes = [UInt8](repeating: 0, count: 200 * 100 * 4)
        bytes.withUnsafeMutableBytes { buffer in
            let context = CGContext(data: buffer.baseAddress, width: 200, height: 100, bitsPerComponent: 8,
                                    bytesPerRow: 200 * 4, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
            context.draw(image.cgImage!, in: CGRect(x: 0, y: 0, width: 200, height: 100))
        }
        return stride(from: 0, to: 200 * 44 * 4, by: 4).contains { bytes[$0..<$0 + 3] != [0, 0, 255] }
    }

    /// SwiftUI's controls, divider and navigation stack draw under a dark color scheme, however it was set.
    private static func darkChrome() {
        func draws<V: View>(_ view: V, _ name: String) {
            for dark in [false, true] {
                // The padding keeps the background beside a view as wide as the screen.
                let content = VStack { view.padding(4).measured("view") }
                let result = dark ? screen(content, dark: true, height: 240) : screen(content.colorScheme(.dark), height: 240)
                precondition(result.ink("view") != result.background(beside: "view"), "\(name) draws dark")
            }
        }
        draws(Divider(), "Divider")
        draws(Toggle(isOn: .constant(true)) { Text("Marsh") }, "Toggle")
        draws(Slider(value: .constant(0.5)), "Slider")
        // A spinner is slow to render to an image: the view the hosting view gains for it and for a
        // segmented control is what is checked.
        func mounts<V: View>(_ view: V, _ name: String) {
            for dark in [false, true] {
                let host = UIHostingController(rootView: view.colorScheme(.dark))
                let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
                window.overrideUserInterfaceStyle = dark ? .dark : .light
                window.rootViewController = host
                window.makeKeyAndVisible()
                window.layoutIfNeeded()
                precondition(!host.view.subviews.isEmpty, "\(name) lays out dark")
                window.isHidden = true
                window.rootViewController = nil
            }
        }
        mounts(ProgressView(), "ProgressView")
        mounts(Picker("Marsh", selection: .constant(0)) { Text("Quail").tag(0) }.pickerStyle(.segmented), "Picker")
        let stack = NavigationStack {
            List {
                Section {
                    Text("Marsh").measured("row")
                } header: {
                    Text("Quail").measured("header")
                }
            }.navigationTitle("Heron")
        }
        for result in [screen(stack, dark: true), screen(stack.colorScheme(.dark))] {
            for key in ["row", "header"] {
                let frame = result.frames[key]!
                precondition(result.ink(key) != result.background(beside: key), "A stack's list draws its \(key)")
                precondition(frame.width > 0 && frame.height > 0, "A stack's list lays out its \(key)")
            }
        }
    }

    /// A dynamic background follows the window's style, set before or after the view joins it.
    private static func dynamicBackground() {
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
        let early = UIView(frame: .zero), late = UIView(frame: .zero)
        early.backgroundColor = .systemBackground
        window.addSubview(early)
        window.addSubview(late)
        func white(_ view: UIView) -> CGFloat {
            let color = view.layer.backgroundColor!
            return color.components![0]
        }
        for (style, expected) in [(UIUserInterfaceStyle.dark, CGFloat(0)), (.light, 1), (.dark, 0)] {
            window.overrideUserInterfaceStyle = style
            late.backgroundColor = .systemBackground
            window.layoutIfNeeded()
            precondition(white(early) == expected && white(late) == expected, "A dynamic background follows the window")
        }
        early.backgroundColor = .white
        window.layoutIfNeeded()
        precondition(white(early) == 1, "A fixed background stays")
    }

    private static func namedColors() {
        let result = screen(VStack {
            Text("MMMM").foregroundStyle(.black).measured("black")
            Text("MMMM").foregroundStyle(.white).measured("white")
        }.background(Color(UIColor.blue)))
        let named = screen(VStack {
            Text("MMMM").foregroundStyle(.blue).measured("named")
            Text("MMMM").foregroundStyle(Color(UIColor.systemBlue)).measured("system")
        })
        let system = named.ink("system")
        precondition(system[2] > 200 && system[0] < 100, "The system's blue: \(system)")
        near(named.ink("named"), system, "Text in the named blue")
        near(result.ink("black").map { min($0, 255) }, [0, 0, 0], "Black text")
        let white = result.frames["white"]!
        precondition(stride(from: white.minX, to: white.maxX, by: 1.0 / 3).contains {
            result.color($0, white.midY) == [255, 255, 255]
        }, "White text")
        near(screen(Text("MMMM").foregroundStyle(.blue).measured("blue")).ink("blue"), [0, 136, 255], "Blue text")
    }

    /// The secondary level of a color has half its opacity (SwiftUI/Tint/secondary_over_color).
    private static func secondaryOfColor() {
        let result = screen(VStack {
            Text(verbatim: "MMMM").foregroundStyle(.secondary).measured("text")
        }.foregroundStyle(.red))
        near(result.ink("text"), [255, 156, 158], "Secondary of a color")
    }

    private static func appForeground() {
        let title = "Marsh Quail"
        let red = [255, 56, 60], secondary = [133, 133, 139], tertiary = [187, 187, 193]
        let own = screen(List {
            Section {
                Text(verbatim: title).measured("row")
            } header: {
                Text(verbatim: title).foregroundStyle(.red).measured("red")
            }
            Section {
                Text(verbatim: title).foregroundStyle(.secondary).measured("rowSecondary")
            } header: {
                Text(verbatim: title).foregroundStyle(.primary).measured("primary")
            }
            Section {
                Rectangle().frame(width: 40, height: 20).foregroundStyle(.red).measured("shape")
            } header: {
                Text(verbatim: title).foregroundStyle(.secondary).measured("secondary")
            }
        })
        near(own.ink("red"), red, "The header text's own color")
        near(own.ink("primary"), secondary, "Primary in a header is the header's color")
        near(own.ink("secondary"), tertiary, "Secondary in a header is one level below")
        near(own.ink("row"), [0, 0, 0], "A row without a style")
        near(own.ink("rowSecondary"), [138, 138, 142], "Secondary in a row is the secondary label")
        near(own.ink("shape"), red, "A shape takes the foreground style")

        let inherited = screen(List {
            Section(title) {
                Text(verbatim: title).foregroundStyle(Color(UIColor.blue)).measured("row")
            }
            Section {
                Text(verbatim: title).measured("redRow")
            } header: {
                Text(verbatim: title).measured("header")
            }
        }.foregroundStyle(.red))
        near(inherited.ink("header"), red, "The app's inherited color wins in a header")
        near(inherited.ink("redRow"), red, "The inherited color reaches rows")
        near(inherited.ink("row"), [0, 0, 255], "A text's own color wins over the inherited one")

        let fonts = screen(VStack {
            Text(verbatim: title).font(.system(size: 17, weight: .semibold)).measured("system")
            Text(verbatim: title).font(.headline).measured("headline")
            Text(verbatim: title).font(.system(size: 17)).measured("regular")
            Text(verbatim: title).font(.body).measured("body")
            Text(verbatim: title).font(.system(size: 34)).measured("large")
        })
        precondition(fonts.frames["system"]!.size == fonts.frames["headline"]!.size, "A semibold system font of 17 points")
        precondition(fonts.frames["regular"]!.size == fonts.frames["body"]!.size, "A system font is regular by default")
        precondition(fonts.frames["large"]!.height > 1.8 * fonts.frames["body"]!.height, "The system font has the size asked for")
    }

    /// The setting has no serif or rounded face, so those designs take the default's
    /// (docs/spec/SwiftUI/CustomFonts.md, R3).
    private static func systemDesigns() {
        let plain = Font.system(size: 17)
        for design in [Font.Design.default, .serif, .rounded, .monospaced] {
            precondition(Font.system(size: 17, design: design) != plain, "A design that was asked for is kept")
        }
        func text(_ string: String, _ design: Font.Design?) -> some View {
            Text(verbatim: string).font(.system(size: 17, design: design))
        }
        let result = screen(VStack {
            text("Marsh Quail", nil).measured("omitted")
            text("Marsh Quail", .serif).measured("serif")
            text("Marsh Quail", .rounded).measured("rounded")
        })
        let omitted = result.frames["omitted"]!.size
        precondition(omitted.width > 0 && result.frames["serif"]!.size == omitted, "Serif takes the default face")
        precondition(result.frames["rounded"]!.size == omitted, "Rounded takes the default face")
    }

    /// Medium is a weight of its own value, drawn with the setting's regular face.
    private static func mediumWeight() {
        precondition(Font.Weight.medium != .regular && Font.Weight.medium != .semibold, "Medium is its own weight")
        precondition(Font.system(size: 17, weight: .medium) != .system(size: 17, weight: .regular),
                     "A medium font is not the regular one")
        func text(_ weight: Font.Weight) -> some View {
            Text(verbatim: "Marsh Quail").font(.system(size: 17, weight: weight))
        }
        let result = screen(VStack {
            text(.regular).measured("regular")
            text(.medium).measured("medium")
            text(.semibold).measured("semibold")
        })
        let medium = result.frames["medium"]!.size
        precondition(medium.width > 0 && medium == result.frames["regular"]!.size, "Medium takes the regular face")
        precondition(medium.width != result.frames["semibold"]!.width, "Semibold takes the bold face")
    }

    /// A named font takes a face its family has for a weight, here the bold one.
    private static func customWeight() {
        func text(_ font: Font) -> some View { Text(verbatim: "Marsh Quail").font(font) }
        let named = Font.custom("LiberationSans", fixedSize: 17)
        let result = screen(VStack {
            text(named).measured("regular")
            text(named.weight(.heavy)).measured("heavy")
            text(named.bold()).measured("bold")
        })
        let heavy = result.frames["heavy"]!.size
        precondition(heavy == result.frames["bold"]!.size, "Heavy takes the bold face")
        precondition(heavy.width > result.frames["regular"]!.width, "The bold face is wider")
    }

    private static func outsideList() {
        let title = "Marsh Quail"
        let result = screen(VStack {
            Section {
                Text(verbatim: title).font(.body).measured("body")
            } header: {
                Text(verbatim: title).measured("header")
            }
        })
        precondition(result.frames["header"]!.size == result.frames["body"]!.size, "No header font outside a list")
        near(result.background(beside: "header"), [255, 255, 255], "The hosting view's light background")
        near(screen(Text(verbatim: title).measured("text"), dark: true).background(beside: "text"), [0, 0, 0],
             "The hosting view follows the window's dark style")
    }
}
