// SPDX-License-Identifier: Apache-2.0
// An app of the item UIKit/DragDistances: how far one finger's drag carries scroll views and sliders, and
// what an app reads while it does. Every view has a fixed frame, and each slider is dragged once, so that
// no step's start depends on where an earlier one ended.
import SwiftUI
import UIKit

// Not isolated, so that every callback can write to it; all of them come on the main thread.
enum Log {
    nonisolated(unsafe) static var finger = CGPoint.zero
    nonisolated(unsafe) private static var counts: [String: Int] = [:]

    static func number(_ value: Double) -> String { "\((value * 100_000).rounded() / 100_000)" }

    static func point(_ value: CGPoint) -> String { "(\(number(value.x)),\(number(value.y)))" }

    static func line(_ text: String) { print("DRAG: \(text) finger \(point(finger))") }

    // Only the first lines of each kind of a touch: the rest repeats the rule at times that no replay has.
    static func first(_ kind: String, _ text: String) {
        counts[kind, default: 0] += 1
        if counts[kind]! <= 3 { line("\(kind) \(text)") }
    }

    static func newTouch() { counts = [:] }
}

struct Content: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ScrollView {
                VStack(spacing: 0) {
                    ForEach(0..<100) { index in
                        Text("Row \(index)").frame(width: 180, height: 40)
                    }
                }
            }
            .onScrollGeometryChange(for: CGPoint.self, of: { $0.contentOffset }) { _, offset in
                Log.first("down offset", Log.point(offset))
            }
            .onScrollPhaseChange { old, new in Log.line("down phase \(old) \(new)") }
            .frame(width: 180, height: 300)
            .padding(.leading, 16)
            .padding(.top, 70)
            ScrollView(.horizontal) {
                HStack(spacing: 0) {
                    ForEach(0..<50) { index in
                        Text("Tile \(index)").frame(width: 80, height: 56)
                    }
                }
            }
            .onScrollGeometryChange(for: CGPoint.self, of: { $0.contentOffset }) { _, offset in
                Log.first("across offset", Log.point(offset))
            }
            .onScrollPhaseChange { old, new in Log.line("across phase \(old) \(new)") }
            .frame(width: 370, height: 56)
            .padding(.leading, 16)
            .padding(.top, 10)
            VStack(spacing: 0) {
                Volume(name: "first", value: 0.2)
                Volume(name: "second", value: 0.8)
                Volume(name: "third", value: 0.2)
                Volume(name: "fourth", value: 0.8)
            }
            .padding(.leading, 31)
            .padding(.top, 10)
            // The UIKit sliders stand here.
            Color.clear.frame(height: 162)
            Form {
                Button("OK") { Log.line("tapped OK") }
            }
            .contentMargins(.vertical, 0, for: .scrollContent)
            .frame(width: 402, height: 110)
            Spacer(minLength: 0)
        }
        .frame(width: 402, height: 874, alignment: .topLeading)
        .ignoresSafeArea()
    }
}

struct Volume: View {
    let name: String
    @State var value: Double

    var body: some View {
        Slider(value: $value, onEditingChanged: { editing in
            Log.line("\(name) editing \(editing) value \(Log.number(value))")
        })
        .accessibilityLabel(name)
        .onChange(of: value) { _, new in Log.first("\(name) value", Log.number(new)) }
        .frame(width: 340, height: 39)
    }
}

final class Root: UIViewController, UIScrollViewDelegate {
    let scroll = UIScrollView(frame: CGRect(x: 206, y: 70, width: 180, height: 300))
    var sliders: [UISlider] = []

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white
        let host = UIHostingController(rootView: Content())
        addChild(host)
        host.view.frame = view.bounds
        view.addSubview(host.view)
        host.didMove(toParent: self)
        scroll.contentInsetAdjustmentBehavior = .never
        scroll.contentSize = CGSize(width: 180, height: 4000)
        for index in 0..<100 {
            let label = UILabel(frame: CGRect(x: 0, y: CGFloat(index) * 40, width: 180, height: 40))
            label.text = "Line \(index)"
            scroll.addSubview(label)
        }
        // Nor a scroll view's delegate or target-action for a control; the window's observer reads there.
        #if canImport(Darwin)
        scroll.delegate = self
        #endif
        view.addSubview(scroll)
        for (index, value) in [Float(0.2), 0.8, 0.8, 0.2].enumerated() {
            let slider = UISlider(frame: CGRect(x: 31, y: 606 + CGFloat(index) * 39, width: 340, height: 31))
            slider.value = value
            slider.accessibilityLabel = "UIKit \(index)"
            #if canImport(Darwin)
            slider.addAction(UIAction { [weak slider] _ in
                Log.first("slider\(index) valueChanged", Log.number(Double(slider?.value ?? -1)))
            }, for: .valueChanged)
            #endif
            view.addSubview(slider)
            sliders.append(slider)
        }
    }

    var state: [String] {
        ["scroll \(Log.point(scroll.contentOffset))"]
            + sliders.enumerated().map { "slider\($0.offset) \(Log.number(Double($0.element.value)))" }
    }

    func scrollViewWillBeginDragging(_ scrollView: UIScrollView) {
        Log.line("willBeginDragging \(Log.point(scrollView.contentOffset))")
    }

    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        Log.first("didScroll", Log.point(scrollView.contentOffset))
    }

    func scrollViewWillEndDragging(_ scrollView: UIScrollView, withVelocity velocity: CGPoint,
                                   targetContentOffset: UnsafeMutablePointer<CGPoint>) {
        Log.line("willEndDragging \(Log.point(scrollView.contentOffset)) to \(Log.point(targetContentOffset.pointee))")
    }

    func scrollViewDidEndDragging(_ scrollView: UIScrollView, willDecelerate decelerate: Bool) {
        Log.line("didEndDragging \(Log.point(scrollView.contentOffset)) \(decelerate)")
    }
}

/// Tells where the finger is, and what the UIKit views hold as it moves them.
final class Window: UIWindow {
    private var before: [String] = []

    override func sendEvent(_ event: UIEvent) {
        guard let touch = event.allTouches?.first, let root = rootViewController as? Root else {
            return super.sendEvent(event)
        }
        Log.finger = touch.location(in: self)
        let phase = touch.phase
        if phase == .began {
            Log.newTouch()
            before = root.state
            Log.line("down")
        }
        super.sendEvent(event)
        let now = root.state
        let changed = zip(before, now).filter { $0 != $1 }.map(\.1).joined(separator: " ")
        before = now
        if phase == .moved && !changed.isEmpty { Log.first("move", changed) }
        if phase == .ended { Log.line("up \(now.joined(separator: " "))") }
    }
}

final class Delegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?

    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let window = Window(frame: UIScreen.main.bounds)
        window.rootViewController = Root()
        window.makeKeyAndVisible()
        self.window = window
        return true
    }
}

setvbuf(stdout, nil, _IOLBF, 0)
_ = UIApplicationMain(CommandLine.argc, CommandLine.unsafeArgv, nil, NSStringFromClass(Delegate.self))
