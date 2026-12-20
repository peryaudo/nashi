// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
private final class Journal {
    var events: [String] = []
}

private final class Controller: UIViewController {
    let name: String
    let journal: Journal

    init(_ name: String, _ journal: Journal) {
        self.name = name
        self.journal = journal
        super.init(nibName: nil, bundle: nil)
    }
    required init?(coder: NSCoder) { return nil }
    override func loadView() { view = UIView(frame: .zero) }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        journal.events.append(name + ".willAppear." + String(animated))
    }
    override func viewIsAppearing(_ animated: Bool) {
        super.viewIsAppearing(animated)
        journal.events.append(name + ".isAppearing." + String(animated))
    }
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        journal.events.append(name + ".didAppear." + String(animated))
    }
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        journal.events.append(name + ".willDisappear." + String(animated))
    }
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        journal.events.append(name + ".didDisappear." + String(animated))
    }
}

@MainActor
func probe_UIKit_UIViewController_dismiss_stack_fullscreen_a(_ r: Recorder) {
    let journal = Journal()
    let a = Controller("A", journal)
    let b = Controller("B", journal)
    let c = Controller("C", journal)
    let window = UIWindow(frame: UIScreen.main.bounds)
    defer {
        if a.presentedViewController != nil { a.dismiss(animated: false) }
        window.isHidden = true
        window.rootViewController = nil
    }
    window.rootViewController = a
    window.makeKeyAndVisible()
    _ = ProbeRunLoop.run(until: { journal.events.contains("A.didAppear.false") }, timeout: 0.2)
    b.modalPresentationStyle = .fullScreen
    c.modalPresentationStyle = .fullScreen
    var bPresented = false
    a.present(b, animated: false) { bPresented = true }
    _ = ProbeRunLoop.run(until: { bPresented }, timeout: 0.2)
    var cPresented = false
    b.present(c, animated: false) { cPresented = true }
    _ = ProbeRunLoop.run(until: { cPresented }, timeout: 0.2)
    r.record("presented", [bPresented, cPresented])
    r.record("attachedBefore", [a.view.window != nil, b.view.window != nil, c.view.window != nil])
    journal.events.removeAll()
    var dismissed = false
    a.dismiss(animated: false) {
        journal.events.append("completion")
        dismissed = true
    }
    journal.events.append("returned")
    _ = ProbeRunLoop.run(until: { dismissed }, timeout: 0.2)
    r.record("dismissed", dismissed)
    r.record("events", journal.events)
    r.record("references", [a.presentedViewController == nil, b.presentingViewController == nil,
                            b.presentedViewController == nil, c.presentingViewController == nil])
    r.record("attachedAfter", [a.view.window != nil, b.view.window != nil, c.view.window != nil])
}
