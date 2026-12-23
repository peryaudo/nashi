// SPDX-License-Identifier: Apache-2.0
// Logs what a tap does: hit testing, the touch methods along the responder chain and tap recognizers.
// Each cell of the grid is one case and is tapped once (scenario.json, docs/spec/UIKit/TouchEvents.md).
import Foundation
import UIKit
#if canImport(Darwin)
import Darwin
#else
import Glibc
#endif

@MainActor
enum Log {
    static let launched = ProcessInfo.processInfo.systemUptime
    static var lastTimestamp = 0.0
    static var touch: ObjectIdentifier?
    static var event: ObjectIdentifier?
    static var taps = 0

    // The order in which competing recognizers are asked whether to begin differs between runs of the
    // simulator, so those lines wait for the next other one and are written by recognizer.
    static var asked: [(name: String, text: String)] = []

    static func ask(_ name: String, _ text: String) { asked.append((name, text)) }

    static func line(_ text: String) {
        let waiting = asked.enumerated().sorted { ($0.element.name, $0.offset) < ($1.element.name, $1.offset) }
        asked = []
        for entry in waiting { write(entry.element.text) }
        write(text)
    }

    static func write(_ text: String) {
        print("NASHI_TOUCH: \(text)")
        fflush(nil)
    }

    static func name(_ object: AnyObject?) -> String {
        guard let object else { return "nil" }
        if let window = object as? LogWindow { return window.label }
        if let view = object as? LogView { return view.label }
        if object is LogController { return "controller" }
        if object is LogApplication { return "application" }
        if object is LogDelegate { return "delegate" }
        if object is UIWindow { return "other-window" }
        if object is UIView { return "other-view" }
        if object is UIViewController { return "other-controller" }
        return "other"
    }

    static func point(_ value: CGPoint) -> String { "(\(Int(value.x.rounded())),\(Int(value.y.rounded())))" }

    // The app names its recognizers "r" and a number; the system's are not listed.
    static func own(_ recognizer: UIGestureRecognizer) -> String? {
        guard let name = recognizer.name, name.first == "r", name.dropFirst().first?.isNumber == true else { return nil }
        return name
    }

    static func recognizers(_ values: [UIGestureRecognizer]?) -> String {
        guard let values else { return "nil" }
        return "[" + values.compactMap(own).joined(separator: ",") + "]"
    }

    static func states(_ view: UIView?) -> String {
        var result: [String] = []
        var cursor = view
        while let current = cursor {
            for recognizer in current.gestureRecognizers ?? [] {
                if let name = own(recognizer) { result.append("\(name)=\(recognizer.state.rawValue)") }
            }
            cursor = current.superview
        }
        return result.joined(separator: ",")
    }

    // The full values at the view the touch is delivered to, the name alone further along the chain.
    static func callback(_ responder: UIResponder, _ method: String, _ touches: Set<UITouch>, _ event: UIEvent?) {
        let receiver = name(responder)
        guard let found = touches.first, let view = responder as? LogView, found.view === view || found.view == nil else {
            line("\(receiver) \(method)")
            return
        }
        let ordered = found.timestamp >= lastTimestamp && found.timestamp >= launched
            && found.timestamp <= ProcessInfo.processInfo.systemUptime
        lastTimestamp = found.timestamp
        var text = "\(receiver) \(method) count=\(touches.count) phase=\(found.phase.rawValue) taps=\(found.tapCount)"
        text += " type=\(found.type.rawValue) view=\(name(found.view)) window=\(name(found.window))"
        text += " at=\(point(found.location(in: view))) screen=\(point(found.location(in: nil)))"
        text += " previous=\(point(found.previousLocation(in: nil))) ordered=\(ordered)"
        text += " recognizers=\(recognizers(found.gestureRecognizers))"
        text += " sameTouch=\(ObjectIdentifier(found) == Log.touch)"
        if let event {
            text += " sameEvent=\(ObjectIdentifier(event) == Log.event)"
            text += " eventType=\(event.type.rawValue) subtype=\(event.subtype.rawValue)"
            text += " all=\(event.allTouches?.count ?? -1) forView=\(event.touches(for: view)?.count ?? -1)"
            if let window = found.window { text += " forWindow=\(event.touches(for: window)?.count ?? -1)" }
            for recognizer in view.gestureRecognizers ?? [] {
                if let name = Log.own(recognizer) { text += " for.\(name)=\(event.touches(for: recognizer)?.count ?? -1)" }
            }
        } else {
            text += " event=nil"
        }
        line(text)
        line("\(receiver) states \(states(view))")
    }
}

final class LogView: UIView {
    let label: String
    var forwards = true
    var begins = true
    var leavesOnBegan = false

    init(_ label: String, _ frame: CGRect, gray: CGFloat = 0.8) {
        self.label = label
        super.init(frame: frame)
        backgroundColor = UIColor(red: gray, green: gray, blue: gray, alpha: 1)
    }
    required init?(coder: NSCoder) { fatalError("Views are made in code") }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        Log.callback(self, "began", touches, event)
        if leavesOnBegan { removeFromSuperview() }
        if forwards { super.touchesBegan(touches, with: event) }
    }
    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        Log.callback(self, "moved", touches, event)
        if forwards { super.touchesMoved(touches, with: event) }
    }
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        Log.callback(self, "ended", touches, event)
        if forwards { super.touchesEnded(touches, with: event) }
    }
    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        Log.callback(self, "cancelled", touches, event)
        if forwards { super.touchesCancelled(touches, with: event) }
    }
    override func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        guard let name = Log.own(gestureRecognizer) else { return super.gestureRecognizerShouldBegin(gestureRecognizer) }
        Log.ask(name, "\(label) viewShouldBegin \(name)")
        return begins
    }
}

final class LogController: UIViewController {
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        Log.callback(self, "began", touches, event)
        super.touchesBegan(touches, with: event)
    }
    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        Log.callback(self, "moved", touches, event)
        super.touchesMoved(touches, with: event)
    }
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        Log.callback(self, "ended", touches, event)
        super.touchesEnded(touches, with: event)
    }
    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        Log.callback(self, "cancelled", touches, event)
        super.touchesCancelled(touches, with: event)
    }
}

final class LogWindow: UIWindow {
    var label = "window"
    var passesThrough = false

    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        var found = super.hitTest(point, with: event)
        if passesThrough, !(found is LogView) || found === rootViewController?.view { found = nil }
        if event != nil { Log.line("\(label) hitTest \(Log.point(point)) -> \(Log.name(found))") }
        return found
    }
    override func becomeKey() {
        super.becomeKey()
        Log.line("\(label) becomeKey")
    }
    override func resignKey() {
        super.resignKey()
        Log.line("\(label) resignKey")
    }
    override func sendEvent(_ event: UIEvent) {
        guard event.type == .touches, let touch = event.allTouches?.first else {
            super.sendEvent(event)
            return
        }
        let phase = touch.phase.rawValue
        Log.line("\(label) sendEvent phase=\(phase) view=\(Log.name(touch.view))")
        super.sendEvent(event)
        Log.line("\(label) sent phase=\(phase) view=\(Log.name(touch.view))")
    }
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        Log.callback(self, "began", touches, event)
        super.touchesBegan(touches, with: event)
    }
    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        Log.callback(self, "moved", touches, event)
        super.touchesMoved(touches, with: event)
    }
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        Log.callback(self, "ended", touches, event)
        super.touchesEnded(touches, with: event)
    }
    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        Log.callback(self, "cancelled", touches, event)
        super.touchesCancelled(touches, with: event)
    }
}

final class LogApplication: UIApplication {
    var progress: UIView?

    override func sendEvent(_ event: UIEvent) {
        guard event.type == .touches, let touch = event.allTouches?.first else {
            super.sendEvent(event)
            return
        }
        let phase = touch.phase
        if phase == .began {
            Log.taps += 1
            Log.touch = ObjectIdentifier(touch)
            Log.event = ObjectIdentifier(event)
            Log.line("tap \(Log.taps)")
        }
        Log.line("application sendEvent phase=\(phase.rawValue)")
        super.sendEvent(event)
        // Changes the tree once per tap, so that each step of the scenario waits for its own tap.
        if phase == .ended { progress?.frame.size.width = CGFloat(Log.taps) * 4 }
    }
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        Log.callback(self, "began", touches, event)
        super.touchesBegan(touches, with: event)
    }
    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        Log.callback(self, "moved", touches, event)
        super.touchesMoved(touches, with: event)
    }
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        Log.callback(self, "ended", touches, event)
        super.touchesEnded(touches, with: event)
    }
    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        Log.callback(self, "cancelled", touches, event)
        super.touchesCancelled(touches, with: event)
    }
}

// Logs what it is asked and answers with what the case sets.
@MainActor
final class Asked: NSObject, UIGestureRecognizerDelegate {
    var receives = true
    var begins = true

    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive event: UIEvent) -> Bool {
        Log.line("delegate shouldReceiveEvent \(gestureRecognizer.name ?? "?")")
        return true
    }
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        Log.line("delegate shouldReceiveTouch \(gestureRecognizer.name ?? "?")"
                 + " phase=\(touch.phase.rawValue) view=\(Log.name(touch.view))")
        return receives
    }
    func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        let name = gestureRecognizer.name ?? "?"
        Log.ask(name, "delegate shouldBegin \(name) state=\(gestureRecognizer.state.rawValue)")
        return begins
    }
}

@MainActor
final class Simultaneous: NSObject, UIGestureRecognizerDelegate {
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer,
                           shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer) -> Bool { true }
}

@MainActor
final class RequiresFailure: NSObject, UIGestureRecognizerDelegate {
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer,
                           shouldRequireFailureOf otherGestureRecognizer: UIGestureRecognizer) -> Bool {
        otherGestureRecognizer.name != nil
    }
}

@MainActor
final class Target: NSObject {
    let label: String
    var changes: ((UITapGestureRecognizer) -> Void)?

    init(_ label: String) { self.label = label }

    @objc func tapped(_ recognizer: UITapGestureRecognizer) {
        let name = recognizer.name ?? "?"
        var text = "action \(label) \(name) state=\(recognizer.state.rawValue) view=\(Log.name(recognizer.view))"
        text += " at=\(Log.point(recognizer.location(in: recognizer.view)))"
        text += " screen=\(Log.point(recognizer.location(in: nil))) touches=\(recognizer.numberOfTouches)"
        Log.line(text)
        changes?(recognizer)
        DispatchQueue.main.async {
            MainActor.assumeIsolated { Log.line("after \(name) state=\(recognizer.state.rawValue)") }
        }
    }

    @objc func tappedAlone() { Log.line("action \(label) without argument") }
}

final class LogDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?
    private var others: [UIWindow] = []
    private var kept: [NSObject] = []

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        Log.callback(self, "began", touches, event)
        super.touchesBegan(touches, with: event)
    }
    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        Log.callback(self, "moved", touches, event)
        super.touchesMoved(touches, with: event)
    }
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        Log.callback(self, "ended", touches, event)
        super.touchesEnded(touches, with: event)
    }
    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        Log.callback(self, "cancelled", touches, event)
        super.touchesCancelled(touches, with: event)
    }

    private func frame(ofCell index: Int) -> CGRect {
        CGRect(x: 20 + CGFloat(index % 2) * 200, y: 66 + CGFloat(index / 2) * 52, width: 160, height: 44)
    }

    // Cell i of two columns; scenario.json taps inside each.
    private func cell(_ index: Int, in root: UIView) -> LogView {
        let view = LogView("c\(index)", frame(ofCell: index))
        root.addSubview(view)
        return view
    }

    @discardableResult
    private func child(_ suffix: String, of parent: LogView, _ frame: CGRect, gray: CGFloat = 0.6) -> LogView {
        let view = LogView(parent.label + suffix, frame, gray: gray)
        parent.addSubview(view)
        return view
    }

    private func inner(of parent: LogView) -> LogView {
        child(".child", of: parent, CGRect(x: 20, y: 4, width: 120, height: 36))
    }

    @discardableResult
    private func recognizer(_ name: String, on view: UIView, asked: Bool = true) -> UITapGestureRecognizer {
        let target = Target("target")
        let recognizer = UITapGestureRecognizer(target: target, action: #selector(Target.tapped(_:)))
        recognizer.name = name
        kept.append(target)
        if asked {
            let delegate = Asked()
            recognizer.delegate = delegate
            kept.append(delegate)
        }
        view.addGestureRecognizer(recognizer)
        return recognizer
    }

    private func asked(_ recognizer: UIGestureRecognizer) -> Asked { recognizer.delegate as! Asked }

    private func buildViews(_ root: UIView) {
        let full = CGRect(x: 0, y: 0, width: 160, height: 44)
        _ = cell(0, in: root)

        let middle = inner(of: cell(1, in: root))
        child(".grandchild", of: middle, CGRect(x: 20, y: 4, width: 80, height: 28), gray: 0.4)

        inner(of: cell(2, in: root)).forwards = false

        let overlap = cell(3, in: root)
        child(".behind", of: overlap, CGRect(x: 0, y: 0, width: 100, height: 44))
        child(".front", of: overlap, CGRect(x: 60, y: 0, width: 100, height: 44), gray: 0.4)

        let outside = cell(4, in: root)
        child(".behind", of: outside, full, gray: 0.7)
        let small = child(".small", of: outside, CGRect(x: 10, y: 0, width: 40, height: 44))
        child(".child", of: small, CGRect(x: 30, y: 0, width: 60, height: 44), gray: 0.4)

        let disabled = cell(5, in: root)
        child(".behind", of: disabled, full)
        child(".disabled", of: disabled, full, gray: 0.4).isUserInteractionEnabled = false

        let unseen = cell(6, in: root)
        child(".behind", of: unseen, full)
        child(".transparent", of: unseen, full, gray: 0.4).alpha = 0
        child(".hidden", of: unseen, full, gray: 0.4).isHidden = true
    }

    private func buildRecognizers(_ root: UIView) {
        recognizer("r7", on: cell(7, in: root))
        recognizer("r8", on: cell(8, in: root)).cancelsTouchesInView = false
        recognizer("r9", on: cell(9, in: root)).delaysTouchesBegan = true
        recognizer("r10", on: cell(10, in: root)).delaysTouchesEnded = false
        recognizer("r11", on: cell(11, in: root)).isEnabled = false
        asked(recognizer("r12", on: cell(12, in: root))).begins = false

        let refusing = cell(13, in: root)
        refusing.begins = false
        recognizer("r13", on: refusing)

        asked(recognizer("r14", on: cell(14, in: root))).receives = false

        let above = cell(15, in: root)
        recognizer("r15", on: above)
        _ = inner(of: above)

        let both = cell(16, in: root)
        recognizer("r16parent", on: both)
        recognizer("r16child", on: inner(of: both))

        let together = cell(17, in: root)
        let simultaneous = Simultaneous()
        kept.append(simultaneous)
        recognizer("r17parent", on: together, asked: false).delegate = simultaneous
        recognizer("r17child", on: inner(of: together), asked: false).delegate = simultaneous

        let two = cell(18, in: root)
        recognizer("r18first", on: two)
        recognizer("r18second", on: two)

        let waiting = cell(19, in: root)
        let waits = recognizer("r19waits", on: waiting)
        waits.require(toFail: recognizer("r19other", on: waiting))

        let released = cell(20, in: root)
        let fires = recognizer("r20waits", on: released)
        let fails = recognizer("r20fails", on: released)
        asked(fails).begins = false
        fires.require(toFail: fails)
    }

    private func buildChanges(_ root: UIView) {
        let targets = recognizer("r21", on: cell(21, in: root))
        let first = Target("first"), second = Target("second")
        kept += [first, second]
        targets.addTarget(first, action: #selector(Target.tapped(_:)))
        targets.addTarget(second, action: #selector(Target.tappedAlone))
        targets.addTarget(first, action: #selector(Target.tapped(_:)))

        let remover = Target("remover")
        remover.changes = { recognizer in
            let view = recognizer.view
            view?.removeGestureRecognizer(recognizer)
            view?.removeFromSuperview()
            Log.line("removed view=\(Log.name(recognizer.view))")
        }
        kept.append(remover)
        let removed = UITapGestureRecognizer(target: remover, action: #selector(Target.tapped(_:)))
        removed.name = "r22"
        cell(22, in: root).addGestureRecognizer(removed)

        let leaving = cell(23, in: root)
        let leaves = inner(of: leaving)
        leaves.leavesOnBegan = true
        recognizer("r23parent", on: leaving)
        recognizer("r23child", on: leaves)

        let refused = recognizer("r24", on: cell(24, in: root))
        refused.delaysTouchesBegan = true
        asked(refused).begins = false

        let ruled = cell(25, in: root)
        let requiring = RequiresFailure()
        kept.append(requiring)
        recognizer("r25waits", on: ruled, asked: false).delegate = requiring
        recognizer("r25other", on: ruled)

        // Behind the two windows in front.
        _ = cell(26, in: root)
        _ = cell(27, in: root)
    }

    // A window in front of cell `index`; the left half of its root view holds a view.
    private func front(_ label: String, over index: Int, passesThrough: Bool) {
        let window = LogWindow(frame: frame(ofCell: index))
        window.label = label
        window.passesThrough = passesThrough
        let controller = LogController()
        let root = LogView(label + ".root", CGRect(x: 0, y: 0, width: 160, height: 44), gray: 0.5)
        root.addSubview(LogView(label + ".view", CGRect(x: 0, y: 0, width: 80, height: 44), gray: 0.3))
        controller.view = root
        window.rootViewController = controller
        window.isHidden = false
        others.append(window)
    }

    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        _ = Log.launched
        let window = LogWindow(frame: UIScreen.main.bounds)
        let controller = LogController()
        let root = LogView("root", window.bounds, gray: 1)
        controller.view = root
        buildViews(root)
        buildRecognizers(root)
        buildChanges(root)
        let progress = UIView(frame: CGRect(x: 0, y: 800, width: 0, height: 4))
        progress.isUserInteractionEnabled = false
        progress.backgroundColor = UIColor(red: 0, green: 0, blue: 1, alpha: 1)
        root.addSubview(progress)
        (application as? LogApplication)?.progress = progress
        window.rootViewController = controller
        self.window = window
        window.makeKeyAndVisible()
        front("window2", over: 26, passesThrough: false)
        front("window3", over: 27, passesThrough: true)
        return true
    }
}

UIApplicationMain(CommandLine.argc, CommandLine.unsafeArgv, NSStringFromClass(LogApplication.self),
                  NSStringFromClass(LogDelegate.self))
