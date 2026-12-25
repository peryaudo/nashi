// SPDX-License-Identifier: Apache-2.0

import Foundation
import Observation
import UIKit
import CoreGraphics
import QuartzCore
import Combine
internal import NashiRuntime

@_silgen_name("_NashiConfigureHostedSheet")
@MainActor
private func nashiConfigureHostedSheet(_ controller: UIViewController)

@MainActor internal final class SheetMount {
    let engine = ViewEngine()
    let controller: UIHostingController<AnyView>
    var revision: Int
    var dismissing = false
    private let fromScreen: Bool
    let fromPushedScreen: Bool
    private let dismissal: DismissTarget

    // A sheet presented from inside a navigation screen does not take the presenter's write.
    func inherit(_ environment: EnvironmentValues) {
        var environment = environment
        if fromScreen { environment.dropAccessibilityWrite() }
        // A sheet attached to a bar item is no part of the bar.
        environment[BarItemKey.self] = false
        environment.supplyDismissal(dismissal)
        engine.inheritedEnvironment = environment.outsideTabContent
    }

    init(content: AnyView, environment: EnvironmentValues, revision: Int, screen: NavigationScreen?,
         dismissal: DismissTarget, isCover: Bool) {
        self.revision = revision
        self.dismissal = dismissal
        fromScreen = screen != nil
        fromPushedScreen = screen?.isPushed == true
        controller = UIHostingController(rootView: content, engine: engine)
        controller.modalPresentationStyle = isCover ? .overFullScreen : .formSheet
        inherit(environment)
        engine.presentation = PresentationState(controller: controller, isCover: isCover) { dismissal.whole?.perform() }
        if !isCover { nashiConfigureHostedSheet(controller) }
    }
}

internal nonisolated struct SheetView<Presenter: View, Content: View>: View, LayoutView {
    let presenter: Presenter
    let binding: Binding<Bool>
    let onDismiss: (() -> Void)?
    let content: () -> Content
    var isCover = false
    var body: Never { nashiUnimplemented("PrimitiveView.body") }

    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        let shown = node.presentationValue(of: binding)
        let presenterNode = node.child(0)
        if node.updatesPresenter(revision: revision, shown: shown) {
            node.hasComparedInputs = true
            presenterNode.refreshInstalledContent()
        }
        node.inputRevision = revision
        let dismissal = dismissal(engine: engine, node: node)
        if engine.isRendering, let owner = engine.controller, owner.viewIfLoaded?.window != nil {
            if shown {
                if let mount = node.sheet {
                    // The appearance and the scene phase change the environment without any change of the presenter's inputs.
                    if !mount.dismissing && (mount.revision != revision || node.sheetContentChanged
                        || mount.engine.inheritedEnvironment?.colorScheme != environment.colorScheme
                        || mount.missedPhase(environment)) {
                        mount.revision = revision
                        mount.inherit(environment)
                        mount.controller.rootView = node.sheetContent(content)
                    }
                } else if owner.presentedViewController == nil {
                    let mount = SheetMount(content: node.sheetContent(content), environment: environment, revision: revision,
                                           screen: engine.navigationScreen, dismissal: dismissal, isCover: isCover)
                    node.sheet = mount
                    node.removal = { [weak mount] in mount?.controller.dismiss(animated: false) }
                    engine.enqueueUpdate {
                        owner.present(mount.controller, animated: false)
                        engine.holdAccessibilityWrites()
                    }
                }
            } else if let mount = node.sheet, !mount.dismissing {
                mount.close(engine: engine, node: node, binding: binding, onDismiss: onDismiss)
            }
        }
        var result = engine.build(presenter, node: presenterNode, environment: environment, revision: revision)
        result.keepWhole()
        return result
    }
}
