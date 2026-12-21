// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import UIKit
import ProbeKit

private func coordinates(_ rect: CGRect) -> [Double] {
    [Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)]
}

@MainActor
private func visibleNavigationBars(_ view: UIView) -> [UINavigationBar] {
    guard !view.isHidden else { return [] }
    let own = (view as? UINavigationBar).map { [$0] } ?? []
    return own + view.subviews.flatMap { visibleNavigationBars($0) }
}

private struct Reading: Equatable, Sendable {
    let name: String
    let frame: [Double]
}

private struct Frames: PreferenceKey {
    static let defaultValue: [Reading] = []
    static func reduce(value: inout [Reading], nextValue: () -> [Reading]) {
        value.append(contentsOf: nextValue())
    }
}

private final class Journal: @unchecked Sendable {
    var frames: [String: [Double]] = [:]
    var shown = false
    var writes: [Bool] = []
    var dismissals = 0
    var modalVisible = false
    var setShown: ((Bool) -> Void)?
}

private struct Measured: View {
    let journal: Journal
    let name: String
    var width: CGFloat? = nil
    var height: CGFloat? = nil

    var body: some View {
        Color.red.frame(width: width, height: height)
            .background {
                GeometryReader { proxy in
                    Color.clear.preference(key: Frames.self, value: [Reading(name: name,
                        frame: coordinates(proxy.frame(in: .global)))])
                }
            }
            .onPreferenceChange(Frames.self) { readings in
                for reading in readings { journal.frames[reading.name] = reading.frame }
            }
            .onAppear {
                if name == "modal" { journal.modalVisible = true }
            }
            .onDisappear {
                if name == "modal" { journal.modalVisible = false }
            }
    }
}

private struct Owner: View {
    let journal: Journal
    @State private var shown = false

    var body: some View {
        let binding = Binding(get: { shown }, set: { next in
            journal.writes.append(next)
            journal.shown = next
            shown = next
        })
        journal.setShown = { binding.wrappedValue = $0 }
        return Measured(journal: journal, name: "root")
            .sheet(isPresented: binding, onDismiss: { journal.dismissals += 1 }) {
                NavigationStack {
                    Measured(journal: journal, name: "modal")
                        .toolbar {
                            ToolbarItem {
                                Measured(journal: journal, name: "item", width: 40, height: 30)
                            }
                        }
                }
            }
    }
}

@MainActor
func probe_SwiftUI_Sheet_navigation_bar_geometry(_ r: Recorder) {
    let journal = Journal()
    let host = UIHostingController(rootView: Owner(journal: journal))
    let scenes = UIApplication.shared.connectedScenes
    let scene = scenes.count == 1 ? scenes.first as? UIWindowScene : nil
    let original = scene?.keyWindow
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.windowScene = scene
    let animations = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(false)
    defer {
        journal.setShown = nil
        window.isHidden = true
        window.rootViewController = nil
        original?.makeKey()
        UIView.setAnimationsEnabled(animations)
    }
    window.rootViewController = host
    window.makeKeyAndVisible()

    func recordFrame(_ key: String, _ frame: [Double]?) {
        if let frame {
            r.record(key, frame, as: .geometry)
        } else {
            r.record(key, nil)
        }
    }

    func capture(_ phase: String) {
        window.layoutIfNeeded()
        ProbeRunLoop.run(for: 0.10)
        window.layoutIfNeeded()
        let presented = host.presentedViewController
        r.record(phase + "Binding", journal.shown)
        r.record(phase + "Writes", journal.writes)
        r.record(phase + "Dismissals", journal.dismissals)
        r.record(phase + "ModalVisible", journal.modalVisible)
        r.record(phase + "Presented", presented != nil)
        r.record(phase + "ModalStyle", presented.map { $0.modalPresentationStyle.rawValue })
        recordFrame(phase + "SheetFrame", presented.map {
            coordinates($0.view.convert($0.view.bounds, to: window))
        })
        recordFrame(phase + "RootFrame", journal.frames["root"])
        recordFrame(phase + "ContentFrame", presented == nil ? nil : journal.frames["modal"])
        recordFrame(phase + "ItemFrame", presented == nil ? nil : journal.frames["item"])
        let bars = visibleNavigationBars(window).map {
            coordinates($0.convert($0.bounds, to: window))
        }.sorted { $0.lexicographicallyPrecedes($1) }
        r.record(phase + "BarFrames", bars, as: bars.isEmpty ? .value : .geometry)
    }

    capture("initial")
    journal.setShown?(true)
    capture("presented")
    journal.setShown?(false)
    capture("dismissed")
}
