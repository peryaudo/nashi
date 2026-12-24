// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import UIKit

final class Marker {}

@MainActor final class Controls {
    static var present: () -> Void = {}
    static var dismiss: () -> Void = {}
}

struct Dismisser: View {
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        Controls.dismiss = { [dismiss] in dismiss() }
        return Text("Modal")
    }
}

struct Presenter: View {
    let marker: Marker
    let style: String
    @State private var shown = false

    var body: some View {
        Controls.present = { shown = true }
        let base = Text("Root")
        return Group {
            switch style {
            case "sheet": base.sheet(isPresented: $shown) { Dismisser() }
            case "cover": base.fullScreenCover(isPresented: $shown) { Dismisser() }
            default: base
            }
        }
    }
}

@MainActor func settle(_ window: UIWindow) {
    window.layoutIfNeeded()
    RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.1))
    window.layoutIfNeeded()
}

// Whether what a hosting controller's content holds is freed once UIKit lets the controller go.
@MainActor func released(_ style: String, presents: Bool) -> Bool {
    weak var held: Marker?
    autoreleasepool {
        let marker = Marker()
        held = marker
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.rootViewController = UIHostingController(rootView: Presenter(marker: marker, style: style))
        window.makeKeyAndVisible()
        settle(window)
        if presents {
            Controls.present()
            settle(window)
            precondition(window.rootViewController?.presentedViewController != nil, "nothing presented")
            Controls.dismiss()
            settle(window)
            settle(window)
            precondition(window.rootViewController?.presentedViewController == nil, "still presented")
        }
        window.isHidden = true
        window.rootViewController = nil
        Controls.present = {}
        Controls.dismiss = {}
    }
    for _ in 0..<3 { RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.1)) }
    return held == nil
}

@MainActor func draw(_ view: some View) {
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.rootViewController = UIHostingController(rootView: view)
    window.makeKeyAndVisible()
    settle(window)
}

@main struct Main {
    @MainActor static func main() {
        let drawing = CommandLine.arguments.dropFirst().first
        switch drawing {
        case "fill": draw(Rectangle().fill(.blue))
        case "stroke": draw(RoundedRectangle(cornerRadius: 4).stroke(Color.green, style: StrokeStyle(lineWidth: 2)))
        case "tint": draw(Button(action: {}) { Rectangle() }.tint(.blue))
        default:
            for style in ["none", "sheet", "cover"] {
                print("\(style) unpresented \(released(style, presents: false))")
                if style != "none" { print("\(style) dismissed \(released(style, presents: true))") }
            }
        }
        if let drawing { print("drawn \(drawing)") }
    }
}
