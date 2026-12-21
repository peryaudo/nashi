// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
private final class Journal {
    var change: ((Bool) -> Void)?
    var model = true
    var writes: [Bool] = []
}

private struct Root: View {
    let journal: Journal
    @State private var value = true

    var body: some View {
        journal.model = value
        let binding = Binding(get: { value }, set: { next in
            journal.writes.append(next)
            value = next
        })
        return Toggle(isOn: binding) { Color.red.frame(width: 20, height: 14) }
            .frame(width: 240)
            .onAppear { journal.change = { value = $0 } }
    }
}

@MainActor
private func descendants(_ view: UIView) -> [UIView] {
    [view] + view.subviews.flatMap { descendants($0) }
}

@MainActor
private func rgba(_ color: UIColor?) -> [Double]? {
    guard let color else { return nil }
    var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
    guard color.getRed(&red, green: &green, blue: &blue, alpha: &alpha) else { return nil }
    return [red, green, blue, alpha].map { Double($0) }
}

@MainActor
func probe_SwiftUI_FormControls_toggle_initially_on_cycle(_ r: Recorder) {
    let journal = Journal()
    let host = UIHostingController(rootView: Root(journal: journal)
        .environment(\.locale, Locale(identifier: "en_US")))
    let originalWindows = UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.keyWindow }
    let original = originalWindows.count == 1 ? originalWindows.first : nil
    let window = UIWindow(frame: UIScreen.main.bounds)
    defer {
        journal.change = nil
        window.isHidden = true
        window.rootViewController = nil
        original?.makeKey()
    }
    window.rootViewController = host
    window.makeKeyAndVisible()
    var initialSwitches: [UISwitch] = []

    func capture(_ phase: String, settle: Double) {
        window.layoutIfNeeded()
        ProbeRunLoop.run(for: settle)
        window.layoutIfNeeded()
        let switches = descendants(host.view).compactMap { $0 as? UISwitch }
        if phase == "initialOn" { initialSwitches = switches }
        r.record(phase + ".sameSwitches", switches.count == initialSwitches.count &&
            zip(switches, initialSwitches).allSatisfy { $0.0 === $0.1 })
        r.record(phase + ".model", journal.model)
        r.record(phase + ".switchValues", switches.map { $0.isOn })
        r.record(phase + ".bindingWrites", journal.writes)
        for (switchIndex, control) in switches.enumerated() {
            let images = descendants(control).compactMap { $0 as? UIImageView }
            let prefix = phase + ".switch" + String(switchIndex)
            r.record(prefix + ".imageCount", images.count)
            for (index, image) in images.enumerated() {
                let key = prefix + ".image" + String(index)
                let frame = image.convert(image.bounds, to: control)
                r.record(key + ".frame", [Double(frame.minX), Double(frame.minY),
                    Double(frame.width), Double(frame.height)], as: .geometry)
                r.record(key + ".hidden", image.isHidden)
                r.record(key + ".alpha", Double(image.alpha))
                r.record(key + ".parentBackground", rgba(image.superview?.backgroundColor))
            }
        }
        r.snapshotCurrent(phase + ".tree", host.view)
    }

    capture("initialOn", settle: 0.08)
    journal.change?(false)
    capture("changedOff", settle: 0.30)
    journal.change?(true)
    capture("changedOn", settle: 0.30)
}
