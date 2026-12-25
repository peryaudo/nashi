// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import UIKit
import ProbeKit

private struct Reading: Equatable, Sendable {
    let name: String
    let frame: [Double]
    let insets: [Double]
}

private struct Readings: PreferenceKey {
    static let defaultValue: [Reading] = []
    static func reduce(value: inout [Reading], nextValue: () -> [Reading]) {
        value.append(contentsOf: nextValue())
    }
}

private struct Item: Identifiable, Equatable, Sendable {
    let id: Int
    var tag = "a"
}

private func describe(_ item: Item?) -> String {
    guard let item else { return "nil" }
    return String(item.id) + item.tag
}

private final class Journal: @unchecked Sendable {
    var events: [String] = []
    var frames: [String: [Double]] = [:]
    var insets: [String: [Double]] = [:]
    var values: [String: String] = [:]
    var labels: [(String, PresentationDetent)] = []
    var show: ((Bool) -> Void)?
    var setItem: ((Item?) -> Void)?
    var select: ((PresentationDetent) -> Void)?
    var revise: (() -> Void)?
    var bump: (() -> Void)?
    var dismiss: (() -> Void)?
    var current: (() -> [String])?

    func label(_ detent: PresentationDetent) -> String {
        labels.first { $0.1 == detent }?.0 ?? "unlisted"
    }
}

private struct Measured: View {
    let journal: Journal
    let name: String
    var width: CGFloat? = nil
    var height: CGFloat? = nil
    var color = Color.red
    var ignoresInsets = false

    var body: some View {
        let measured = color.frame(width: width, height: height)
            .background {
                GeometryReader { proxy in
                    let frame = proxy.frame(in: .global)
                    let insets = proxy.safeAreaInsets
                    Color.clear.preference(key: Readings.self, value: [Reading(name: name,
                        frame: [Double(frame.minX), Double(frame.minY), Double(frame.width), Double(frame.height)],
                        insets: [Double(insets.top), Double(insets.leading), Double(insets.bottom),
                                 Double(insets.trailing)])])
                }
            }
            .onPreferenceChange(Readings.self) { readings in
                for reading in readings {
                    journal.frames[reading.name] = reading.frame
                    journal.insets[reading.name] = reading.insets
                }
            }
            .onAppear { journal.events.append("appear:" + name) }
            .onDisappear {
                journal.events.append("disappear:" + name)
                if name != "root" {
                    journal.frames[name] = nil
                    journal.insets[name] = nil
                }
            }
        return Group {
            if ignoresInsets { measured.ignoresSafeArea() }
            else { measured }
        }
    }
}

private struct Owner: View {
    let journal: Journal
    let make: (Journal, Binding<Bool>, Binding<Item?>, () -> Binding<PresentationDetent>, Int) -> AnyView
    @State private var shown: Bool
    @State private var item: Item?
    @State private var detent: PresentationDetent?
    @State private var revision = 0

    init(journal: Journal, shown: Bool, item: Item?, detent: PresentationDetent?,
         make: @escaping (Journal, Binding<Bool>, Binding<Item?>, () -> Binding<PresentationDetent>, Int) -> AnyView) {
        self.journal = journal
        self.make = make
        _shown = State(initialValue: shown)
        _item = State(initialValue: item)
        _detent = State(initialValue: detent)
    }

    var body: some View {
        let flag = Binding(get: { shown }, set: { next in
            journal.events.append("write:" + String(next))
            shown = next
        })
        let chosen = Binding(get: { item }, set: { next in
            journal.events.append("write:" + describe(next))
            item = next
        })
        let selected = {
            Binding(get: { detent ?? .large }, set: { next in
                journal.events.append("writeDetent:" + journal.label(next))
                detent = next
            })
        }
        journal.show = { shown = $0 }
        journal.setItem = { item = $0 }
        journal.select = { detent = $0 }
        journal.revise = { revision += 1 }
        journal.current = { [String(shown), describe(item), detent.map { journal.label($0) } ?? "-"] }
        return make(journal, flag, chosen, selected, revision)
    }
}

private struct Step {
    var immediate = false
    let act: @MainActor () -> Void

    init(immediate: Bool = false, _ act: @escaping @MainActor () -> Void) {
        self.immediate = immediate
        self.act = act
    }
}

@MainActor
private func observe(_ r: Recorder, _ journal: Journal, shown: Bool = false, item: Item? = nil,
                     detent: PresentationDetent? = nil,
                     make: @escaping (Journal, Binding<Bool>, Binding<Item?>, () -> Binding<PresentationDetent>, Int) -> AnyView,
                     steps: [Step],
                     also: @MainActor (String, UIWindow, UIViewController?) -> Void = { _, _, _ in }) {
    let host = UIHostingController(rootView: Owner(journal: journal, shown: shown, item: item,
                                                   detent: detent, make: make))
    let scenes = UIApplication.shared.connectedScenes
    let scene = scenes.count == 1 ? scenes.first as? UIWindowScene : nil
    let original = scene?.keyWindow
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.windowScene = scene
    window.overrideUserInterfaceStyle = .light
    let animations = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(false)
    func settle() {
        window.layoutIfNeeded()
        ProbeRunLoop.run(for: 0.03)
        window.layoutIfNeeded()
    }
    defer {
        journal.show?(false)
        journal.setItem?(nil)
        settle()
        if host.presentedViewController != nil {
            host.dismiss(animated: false)
            settle()
        }
        journal.show = nil
        journal.setItem = nil
        journal.select = nil
        journal.revise = nil
        journal.bump = nil
        journal.dismiss = nil
        journal.current = nil
        window.isHidden = true
        window.rootViewController = nil
        original?.makeKey()
        UIView.setAnimationsEnabled(animations)
    }
    window.rootViewController = host
    window.makeKeyAndVisible()

    func capture(_ phase: String) {
        settle()
        r.record(phase + "Events", journal.events)
        journal.events = []
        r.record(phase + "State", journal.current?())
        let presented = host.presentedViewController
        r.record(phase + "Presented", presented != nil)
        r.record(phase + "Style", presented.map { $0.modalPresentationStyle.rawValue })
        if let presented {
            let frame = presented.view.convert(presented.view.bounds, to: window)
            r.record(phase + "ControllerFrame", [Double(frame.minX), Double(frame.minY),
                                                 Double(frame.width), Double(frame.height)], as: .geometry)
        }
        r.record(phase + "Frames", journal.frames, as: journal.frames.isEmpty ? .value : .geometry)
        r.record(phase + "Insets", journal.insets, as: journal.insets.isEmpty ? .value : .geometry)
        r.record(phase + "Values", journal.values)
        also(phase, window, presented)
    }

    capture("initial")
    for (index, step) in steps.enumerated() {
        let phase = "step" + String(index)
        step.act()
        if step.immediate {
            r.record(phase + "ImmediateEvents", journal.events)
        }
        capture(phase)
    }
}

/// The window drawn at three pixels per point, as sRGB bytes.
private struct Drawing {
    static let scale = 3
    let width: Int
    let height: Int
    let rowBytes: Int
    let bytes: [UInt8]

    /// The whole window, or a strip of its width that starts `strip.top` points down.
    @MainActor
    init?(_ window: UIWindow, strip: (top: Int, height: Int)? = nil) {
        let format = UIGraphicsImageRendererFormat()
        format.scale = CGFloat(Drawing.scale)
        format.opaque = false
        format.preferredRange = .standard
        var size = window.bounds.size
        var target = window.bounds
        if let strip {
            size.height = CGFloat(strip.height)
            target.origin.y = -CGFloat(strip.top)
        }
        let image = UIGraphicsImageRenderer(size: size, format: format).image { _ in
            window.drawHierarchy(in: target, afterScreenUpdates: true)
        }
        let width = Int(size.width) * Drawing.scale
        let height = Int(size.height) * Drawing.scale
        guard let cg = image.cgImage,
              let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8,
                                      bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue),
              let data = context.data else { return nil }
        context.setBlendMode(.copy)
        context.draw(cg, in: CGRect(x: 0, y: 0, width: width, height: height))
        let rowBytes = context.bytesPerRow
        let start = data.assumingMemoryBound(to: UInt8.self)
        bytes = Array(UnsafeBufferPointer(start: start, count: rowBytes * height))
        self.width = width
        self.height = height
        self.rowBytes = rowBytes
        withExtendedLifetime(context) {}
    }

    func pixel(column: Int, row: Int) -> [Double] {
        guard column >= 0, column < width, row >= 0, row < height else { return [] }
        let offset = row * rowBytes + column * 4
        return (0..<4).map { (Double(bytes[offset + $0]) / 255 * 1_000_000).rounded() / 1_000_000 }
    }

    /// The pixel that holds the point.
    func color(_ x: Double, _ y: Double) -> [Double] {
        pixel(column: Int(x * Double(Drawing.scale)), row: Int(y * Double(Drawing.scale)))
    }
}

private func near(_ a: [Double], _ b: [Double], _ limit: Double) -> Bool {
    a.count == b.count && zip(a, b).reduce(0) { $0 + abs($1.0 - $1.1) } < limit
}

private func points(_ pixels: Int) -> Double {
    (Double(pixels) / Double(Drawing.scale) * 1_000_000).rounded() / 1_000_000
}

/// Where the sheet's own color starts from each side of the screen: left, top, right, bottom.
/// The rows and columns are those through the middle of the content frame.
private func edges(_ drawing: Drawing, fill: [Double], column: Int, row: Int) -> [Int]? {
    guard let left = (0..<drawing.width).first(where: { near(drawing.pixel(column: $0, row: row), fill, 0.1) }),
          let right = (0..<drawing.width).reversed().first(where: {
              near(drawing.pixel(column: $0, row: row), fill, 0.1) }),
          let top = (0..<drawing.height).first(where: { near(drawing.pixel(column: column, row: $0), fill, 0.1) }),
          let bottom = (0..<drawing.height).reversed().first(where: {
              near(drawing.pixel(column: column, row: $0), fill, 0.1) })
    else { return nil }
    return [left, top, right + 1, bottom + 1]
}

@MainActor
func probe_SwiftUI_Covers_indicator_visible_one_detent(_ r: Recorder) {
    let journal = Journal()
    var sheetTop: Int?
    observe(r, journal, make: { journal, flag, _, selected, revision in
        AnyView(Measured(journal: journal, name: "root", color: Color(.sRGB, red: 0.9, green: 0.9, blue: 0.9), ignoresInsets: true)
            .sheet(isPresented: flag, onDismiss: { journal.events.append("onDismiss") }) {
                Measured(journal: journal, name: "modal", color: [Color(.sRGB, red: 0, green: 0.25, blue: 0.75),
                    Color(.sRGB, red: 0.5, green: 0.5, blue: 0.5), Color(.sRGB, red: 0, green: 0, blue: 0)][min(revision, 2)],
                    ignoresInsets: true)
                    .presentationDetents([.medium])
                    .presentationDragIndicator(.visible)
            })
    }, steps: [
        Step { journal.show?(true) },
        Step { journal.revise?() },
        Step { journal.revise?() },
    ], also: { phase, window, presented in
        guard presented != nil, let frame = journal.frames["modal"] else { return }
        // Once the sheet's top is known, only a strip below it is drawn.
        let strip = sheetTop.map { (top: $0 / 3 - 2, height: 40) }
        guard let drawing = Drawing(window, strip: strip) else { return }
        let origin = (strip?.top ?? 0) * 3
        let x = frame[0] + frame[2] / 2
        let y = frame[1] + frame[3] / 2
        let column = Int(x * 3)
        let fill = strip == nil ? drawing.color(x, y) : drawing.pixel(column: column, row: 100)
        r.record(phase + "Fill", fill, as: .sample)
        if sheetTop == nil {
            sheetTop = edges(drawing, fill: fill, column: column, row: Int(y * 3))?[1]
        }
        guard let screenTop = sheetTop else { return }
        r.record(phase + "SheetTop", points(screenTop), as: .geometry)
        if phase == "step0" { window.overrideUserInterfaceStyle = .dark }
        let top = screenTop - origin
        let marked = (top + 3..<top + 72).filter {
            !near(drawing.pixel(column: column, row: $0), fill, 0.03)
        }
        guard let first = marked.first, let last = marked.last else {
            r.record(phase + "Indicator", false)
            return
        }
        let middle = (first + last) / 2
        var left = column
        var right = column
        while left > column - 150, !near(drawing.pixel(column: left - 1, row: middle), fill, 0.03) { left -= 1 }
        while right < column + 150, !near(drawing.pixel(column: right + 1, row: middle), fill, 0.03) { right += 1 }
        r.record(phase + "Indicator", true)
        r.record(phase + "IndicatorRect", [points(left), points(first - top), points(right + 1 - left),
                                           points(last + 1 - first)], as: .geometry)
        r.record(phase + "IndicatorRGBA", drawing.pixel(column: column, row: middle), as: .sample)
    })
}
