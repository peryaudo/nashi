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
        ProbeRunLoop.run(for: 0.06)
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

private struct DetentNumberKey: EnvironmentKey {
    static let defaultValue = 3
}

private extension EnvironmentValues {
    var detentNumber: Int {
        get { self[DetentNumberKey.self] }
        set { self[DetentNumberKey.self] = newValue }
    }
}

private enum Calls {
    nonisolated(unsafe) static var count = 0
    nonisolated(unsafe) static var maxima: [Double] = []
    nonisolated(unsafe) static var numbers: [Int] = []

    nonisolated(unsafe) static var schemes: [String] = []

    static func note(_ context: PresentationDetent.Context) {
        let read = describeScheme(context.colorScheme)
        if !schemes.contains(read) { schemes.append(read) }
        count += 1
        let maximum = Double(context.maxDetentValue)
        if maxima.last != maximum { maxima.append(maximum) }
        let number = context.detentNumber
        if numbers.last != number { numbers.append(number) }
    }

    static func reset() {
        count = 0
        maxima = []
        numbers = []
        schemes = []
    }
}

private func describeScheme(_ scheme: ColorScheme) -> String {
    scheme == .dark ? "dark" : "light"
}

private struct SchemeReader: View {
    let journal: Journal
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        journal.values["content"] = describeScheme(scheme)
        return Color.clear
    }
}

private struct Half: CustomPresentationDetent {
    static func height(in context: Context) -> CGFloat? {
        Calls.note(context)
        return context.maxDetentValue * 0.5
    }
}

private struct Absent: CustomPresentationDetent {
    static func height(in context: Context) -> CGFloat? {
        Calls.note(context)
        return nil
    }
}

private struct ByNumber: CustomPresentationDetent {
    static func height(in context: Context) -> CGFloat? {
        Calls.note(context)
        return CGFloat(context.detentNumber) * 10
    }
}

@MainActor
func probe_SwiftUI_Covers_custom_half_of_maximum(_ r: Recorder) {
    Calls.reset()
    defer { Calls.reset() }
    let journal = Journal()
    observe(r, journal, make: { journal, flag, _, _, revision in
        AnyView(Measured(journal: journal, name: "root")
            .sheet(isPresented: flag, onDismiss: { journal.events.append("onDismiss") }) {
                Measured(journal: journal, name: "modal")
                    .overlay { SchemeReader(journal: journal) }
                    .environment(\.detentNumber, 90)
                    .presentationDetents([.custom(Half.self)])
            }
            .environment(\.detentNumber, 17))
    }, steps: [
        Step { journal.show?(true) },
        Step(immediate: true) { journal.show?(false) },
        Step { journal.show?(true) },
        Step(immediate: true) { journal.show?(false) },
    ], also: { phase, window, _ in
        r.record(phase + "Maxima", Calls.maxima, as: Calls.maxima.isEmpty ? .value : .geometry)
        r.record(phase + "Numbers", Calls.numbers)
        r.record(phase + "Schemes", Calls.schemes)
        Calls.schemes = []
        if phase == "step1" {
            window.overrideUserInterfaceStyle = .dark
        }
    })
}
