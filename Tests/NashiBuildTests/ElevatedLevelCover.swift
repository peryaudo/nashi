// SPDX-License-Identifier: Apache-2.0
// A SwiftUI full-screen cover is presented over the full screen, so that its presenter stays in the window, and
// is updated and closed from there, from the root and from a sheet; and the current context that a child of the root defines traps (docs/spec/UIKit/ElevatedLevel.md).
import Foundation
import SwiftUI
import UIKit

@MainActor private enum Hooks {
    static var bump: (() -> Void)?
    static var close: (() -> Void)?
    static var seen: [Int] = []
    static var dismissals = 0
}

private struct Cover: View {
    let count: Int

    var body: some View {
        Hooks.seen.append(count)
        return Color.clear
    }
}

private struct Presenter: View {
    @State private var shown = true
    @State private var count = 0

    var body: some View {
        Color.clear.fullScreenCover(isPresented: $shown, onDismiss: { Hooks.dismissals += 1 }) {
            Cover(count: count).onAppear {
                Hooks.bump = { count += 1 }
                Hooks.close = { shown = false }
            }
        }
    }
}

private struct InSheet: View {
    @State private var shown = true

    var body: some View {
        Color.clear.sheet(isPresented: $shown) { Presenter() }
    }
}

@MainActor private func wait(_ what: String, until done: () -> Bool) {
    let end = Date(timeIntervalSinceNow: 5)
    while !done() {
        precondition(Date() < end, "timed out: \(what)")
        _ = RunLoop.main.run(mode: .default, before: Date(timeIntervalSinceNow: 0.01))
    }
}

@MainActor private func drive(_ root: some View, depth: Int) {
    (Hooks.bump, Hooks.close, Hooks.seen, Hooks.dismissals) = (nil, nil, [], 0)
    let window = UIWindow(frame: UIScreen.main.bounds)
    let host = UIHostingController(rootView: root)
    window.rootViewController = host
    window.makeKeyAndVisible()
    func chain() -> [UIViewController] {
        var found: [UIViewController] = []
        var next = host.presentedViewController
        while let controller = next {
            found.append(controller)
            next = controller.presentedViewController
        }
        return found
    }
    wait("the cover is up") { chain().count == depth && Hooks.close != nil && chain().last!.view.window != nil }
    let presenter = chain().dropLast().last ?? host
    precondition(chain().last!.modalPresentationStyle == .overFullScreen, "the cover is over the full screen")
    precondition(presenter.view.window === window, "the presenter stays in the window")
    Hooks.bump!()
    wait("the cover's content follows the presenter's state") { Hooks.seen.last == 1 }
    Hooks.close!()
    wait("the cover closes") { chain().count == depth - 1 && Hooks.dismissals == 1 }
    precondition(presenter.view.window === window, "the presenter is in the window after the cover")
    window.isHidden = true
}

private final class Child: UIViewController {}

@main @MainActor private enum Main {
    static func main() {
        if CommandLine.arguments.count > 1 {
            let window = UIWindow(frame: UIScreen.main.bounds)
            let root = UIViewController()
            let child = Child()
            root.addChild(child)
            root.view.addSubview(child.view)
            child.didMove(toParent: root)
            window.rootViewController = root
            window.makeKeyAndVisible()
            child.definesPresentationContext = true
            let presented = UIViewController()
            presented.modalPresentationStyle = CommandLine.arguments[1] == "over" ? .overCurrentContext : .currentContext
            child.present(presented, animated: false)
            return
        }
        drive(Presenter(), depth: 1)
        drive(InSheet(), depth: 2)
    }
}
