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

    // A sheet presented from inside a navigation screen does not take the presenter's write.
    func inherit(_ environment: EnvironmentValues) {
        var environment = environment
        if fromScreen { environment.dropAccessibilityWrite() }
        engine.inheritedEnvironment = environment.outsideTabContent
    }

    init(content: AnyView, environment: EnvironmentValues, revision: Int, screen: NavigationScreen?) {
        self.revision = revision
        fromScreen = screen != nil
        fromPushedScreen = screen?.isPushed == true
        controller = UIHostingController(rootView: content, engine: engine)
        controller.modalPresentationStyle = .formSheet
        inherit(environment)
        nashiConfigureHostedSheet(controller)
    }
}

internal nonisolated struct SheetView<Presenter: View, Content: View>: View, LayoutView {
    let presenter: Presenter
    let binding: Binding<Bool>
    let onDismiss: (() -> Void)?
    let content: () -> Content
    var body: Never { nashiUnimplemented("PrimitiveView.body") }

    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        // The presentation depends on the value; the view that owns it does not.
        let shown = EvaluationContext.mountedBindingRead.withValue(true) {
            EvaluationContext.evaluate(on: node) { binding.wrappedValue }
        }
        let presenterNode = node.child(0)
        // Presenting is an update of the presenter too, though its owner is not evaluated again.
        let presents = node.updateValue as? Bool == false && shown
        node.updateValue = shown
        if node.inputRevision >= 0 && (node.inputRevision != revision || presents) && !node.hasComparedInputs {
            node.hasComparedInputs = true
            presenterNode.refreshInstalledContent()
        }
        node.inputRevision = revision
        if engine.isRendering, let owner = engine.controller, owner.viewIfLoaded?.window != nil {
            if shown {
                if let mount = node.sheet {
                    // The appearance changes the environment without any change of the presenter's inputs.
                    if !mount.dismissing && (mount.revision != revision || node.observedReads.changed(at: "sheet")
                        || mount.engine.inheritedEnvironment?.colorScheme != environment.colorScheme) {
                        mount.revision = revision
                        mount.inherit(environment)
                        mount.controller.rootView = AnyView(node.observing("sheet", content))
                    }
                } else if owner.presentedViewController == nil {
                    let mount = SheetMount(content: AnyView(node.observing("sheet", content)), environment: environment, revision: revision,
                                           screen: engine.navigationScreen)
                    node.sheet = mount
                    node.removal = { [weak mount] in mount?.controller.dismiss(animated: false) }
                    engine.enqueueUpdate {
                        owner.present(mount.controller, animated: false)
                        engine.holdAccessibilityWrites()
                    }
                }
            } else if let mount = node.sheet, !mount.dismissing {
                mount.dismissing = true
                engine.enqueueUpdate {
                    let insets = mount.controller.view.safeAreaInsets
                    mount.controller.dismiss(animated: false) {
                        node.sheet = nil
                        node.removal = nil
                        binding.wrappedValue = false
                        onDismiss?()
                        if let host = mount.engine.host {
                            mount.engine.detachedSheetInsets = insets
                            let rect = CGRect(x: insets.left, y: insets.top,
                                              width: max(0, host.bounds.width - insets.left - insets.right),
                                              height: max(0, host.bounds.height - insets.top - insets.bottom))
                            mount.engine.render(host.root, in: rect)
                        }
                        for action in mount.engine.root.transferNavigationAppearance() { action() }
                        if !mount.fromPushedScreen { engine.holdAccessibilityWrites() }
                        engine.invalidate()
                    }
                }
            }
        }
        return engine.build(presenter, node: presenterNode, environment: environment, revision: revision)
    }
}
