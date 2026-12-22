// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import UIKit

@MainActor private final class TintCounting: UIView {
    var changes = 0
    var changed: (() -> Void)?
    override func tintColorDidChange() {
        changes += 1
        changed?()
    }
}

@MainActor private final class DisappearanceCounting: UIViewController {
    var disappearances = 0
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        disappearances += 1
    }
}

private struct ModifiedByBody: ViewModifier {
    // A body other than the bare content, so that the content is built through its placeholder.
    func body(content: Content) -> some View { content.sheet(isPresented: .constant(false)) { Text("Unshown") } }
}

private struct LoadingList: View {
    @State private var loaded = false
    var body: some View {
        content.navigationTitle("Harbour")
    }
    @ViewBuilder private var content: some View {
        if loaded {
            List { Text("Berth") }.modifier(ModifiedByBody())
        } else {
            Text("").onAppear { loaded = true }
        }
    }
}

@main @MainActor struct PushedScreens {
    static func main() {
        sheetDimsWhatItCovers()
        dynamicTintStaysDynamicBehindASheet()
        presentingAgainAsTheTintReturnsKeepsTheNewSheet()
        fullScreenPresentationKeepsTint()
        arrivingListBehindAModifierHoldsTheLargeTitle()
    }

    private static func require(_ condition: Bool, _ message: String) {
        if !condition { fatalError(message) }
    }

    private static func settle(_ window: UIWindow) {
        for _ in 0..<5 {
            window.layoutIfNeeded()
            RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.02))
        }
    }

    private static func shown(_ controller: UIViewController) -> UIWindow {
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.rootViewController = controller
        window.makeKeyAndVisible()
        settle(window)
        return window
    }

    private static func components(_ color: UIColor) -> [CGFloat] {
        var red: CGFloat = -1, green: CGFloat = -1, blue: CGFloat = -1, alpha: CGFloat = -1
        require(color.getRed(&red, green: &green, blue: &blue, alpha: &alpha), "no components")
        return [red, green, blue, alpha]
    }

    private static func expect(_ view: UIView, _ expected: [CGFloat], _ name: String) {
        let actual = components(view.tintColor)
        require(zip(actual, expected).allSatisfy { abs($0 - $1) < 0.0001 }, "\(name): \(actual), not \(expected)")
    }

    private static func sheetDimsWhatItCovers() {
        let presenter = UIViewController()
        let window = shown(presenter)
        defer { window.isHidden = true; window.rootViewController = nil }
        let inheriting = TintCounting()
        let owning = TintCounting()
        owning.tintColor = UIColor(red: 1, green: 0, blue: 0, alpha: 0.5)
        presenter.view.addSubview(inheriting)
        presenter.view.addSubview(owning)
        let inherited = components(inheriting.tintColor)
        inheriting.changes = 0
        owning.changes = 0
        let sheet = UIViewController()
        presenter.present(sheet, animated: false)
        settle(window)
        // The system tint (0, 136/255, 1) and pure red, each reduced to its luminance.
        expect(inheriting, [0.524185, 0.524185, 0.524185, 0.8], "inherited tint behind a sheet")
        expect(owning, [0.509041, 0.509041, 0.509041, 0.4], "own tint behind a sheet")
        require(inheriting.changes == 1 && owning.changes == 1, "callbacks at presentation \(inheriting.changes) \(owning.changes)")
        expect(sheet.view, inherited, "tint of the sheet")
        let late = UIView()
        presenter.view.addSubview(late)
        expect(late, [0.524185, 0.524185, 0.524185, 0.8], "a view added behind a sheet")
        presenter.dismiss(animated: false)
        settle(window)
        expect(inheriting, inherited, "inherited tint after dismissal")
        expect(owning, [1, 0, 0, 0.5], "own tint after dismissal")
        expect(late, inherited, "late view after dismissal")
        require(inheriting.changes == 2 && owning.changes == 2, "callbacks after dismissal \(inheriting.changes) \(owning.changes)")
    }

    private static func dynamicTintStaysDynamicBehindASheet() {
        let presenter = UIViewController()
        let window = shown(presenter)
        defer { window.isHidden = true; window.rootViewController = nil }
        let light = UIColor(red: 1, green: 0, blue: 0, alpha: 1)
        let dark = UIColor(red: 0, green: 0, blue: 1, alpha: 1)
        let dynamic = UIColor { $0.userInterfaceStyle == .dark ? dark : light }
        let view = TintCounting()
        presenter.view.addSubview(view)
        view.tintColor = dynamic
        func variant(_ style: UIUserInterfaceStyle) -> [CGFloat] {
            components(view.tintColor.resolvedColor(with: UITraitCollection(userInterfaceStyle: style)))
        }
        presenter.present(UIViewController(), animated: false)
        settle(window)
        require(abs(variant(.light)[0] - 0.509041) < 0.0001 && variant(.light)[3] == 0.8, "light \(variant(.light))")
        require(variant(.dark) == [0, 0, 1, 1], "dark \(variant(.dark))")
        view.changes = 0
        view.tintColor = dynamic
        require(view.changes == 0, "callbacks for an unchanged dynamic tint: \(view.changes)")
        presenter.dismiss(animated: false)
        settle(window)
        require(view.tintColor === dynamic, "dynamic tint after dismissal")
    }

    private static func presentingAgainAsTheTintReturnsKeepsTheNewSheet() {
        let presenter = UIViewController()
        let window = shown(presenter)
        defer { window.isHidden = true; window.rootViewController = nil }
        let view = TintCounting()
        presenter.view.addSubview(view)
        let sheet = DisappearanceCounting()
        presenter.present(sheet, animated: false)
        settle(window)
        var presentations = 0
        view.changed = {
            guard view.tintColor.cgColor.alpha == 1, presentations == 0 else { return }
            require(sheet.disappearances == 1, "the tint returned before the old sheet had disappeared")
            presentations += 1
            presenter.present(sheet, animated: false)
        }
        var pending = false
        presenter.dismiss(animated: false) { pending = sheet.isBeingPresented }
        settle(window)
        require(pending, "the dismissal overwrote the new presentation's state")
        require(presentations == 1 && presenter.presentedViewController === sheet, "not presented again")
        require(sheet.disappearances == 1, "disappearances: \(sheet.disappearances)")
        require(!sheet.isBeingDismissed && !sheet.isBeingPresented, "the new presentation is not settled")
        expect(view, [0.524185, 0.524185, 0.524185, 0.8], "tint behind the second sheet")
        view.changed = nil
        presenter.dismiss(animated: false)
        settle(window)
        require(presenter.presentedViewController == nil && sheet.disappearances == 2, "second dismissal")
    }

    private static func fullScreenPresentationKeepsTint() {
        let presenter = UIViewController()
        let window = shown(presenter)
        defer { window.isHidden = true; window.rootViewController = nil }
        let view = presenter.view!
        let resting = components(view.tintColor)
        let cover = UIViewController()
        cover.modalPresentationStyle = .overFullScreen
        presenter.present(cover, animated: false)
        settle(window)
        require(presenter.presentedViewController === cover, "no presentation")
        expect(view, resting, "tint under a cover")
        presenter.dismiss(animated: false)
        settle(window)
    }

    private static func descendants<T: UIView>(_ root: UIView, of type: T.Type) -> [T] {
        ((root as? T).map { [$0] } ?? []) + root.subviews.flatMap { descendants($0, of: type) }
    }

    private static func arrivingListBehindAModifierHoldsTheLargeTitle() {
        let window = shown(UIHostingController(rootView: NavigationStack(path: .constant([1])) {
            Text("Quay").navigationTitle("Docks").navigationDestination(for: Int.self) { _ in LoadingList() }
        }))
        defer { window.isHidden = true; window.rootViewController = nil }
        let titles = descendants(window, of: UILabel.self).filter { $0.text == "Harbour" && $0.font.pointSize == 34 }
        require(titles.count == 1, "large titles: \(titles.count)")
        var ancestor = titles[0].superview
        while let view = ancestor, !(view is UIScrollView) { ancestor = view.superview }
        guard let scroll = ancestor as? UIScrollView else { fatalError("the large title does not scroll with the list") }
        let images = descendants(scroll, of: UIImageView.self).filter { !$0.isHidden && abs($0.alpha - 0.01) < 0.001 }
        require(images.count == 1 && images[0].frame.height > 0, "material images: \(images.count)")
    }
}
