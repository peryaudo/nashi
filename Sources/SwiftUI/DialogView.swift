// SPDX-License-Identifier: Apache-2.0

// The modifier of `alert` and `confirmationDialog`: when the dialog opens and closes
// (docs/spec/SwiftUI/Dialogs.md, "Target behavior").
import Foundation
import UIKit
internal import NashiRuntime

@MainActor internal final class DialogState {
    weak var controller: DialogController?
    var requested = false
    var refused = false
    // Where the modified view stands in its host, for the popover of a confirmation dialog.
    var anchor = CGRect.null
    var observers: [any DialogObserver] = []
}

internal nonisolated struct DialogView<Presenter: View, Actions: View, Message: View>: View, LayoutView {
    let presenter: Presenter
    let kind: DialogKind
    let title: Text
    let visibility: Visibility
    let binding: Binding<Bool>
    // Nil while the presented value is nil.
    let actions: Actions?
    let message: Message?
    var body: Never { nashiUnimplemented("PrimitiveView.body") }

    @MainActor func layout(engine: ViewEngine, node: ViewNode, environment: EnvironmentValues, revision: Int) -> ViewLayout {
        let shown = node.presentationValue(of: binding)
        let presenterNode = node.child(0)
        if node.updatesPresenter(revision: revision, shown: shown) {
            node.hasComparedInputs = true
            presenterNode.refreshInstalledContent()
        }
        node.inputRevision = revision
        var result = engine.build(presenter, node: presenterNode, environment: environment, revision: revision).keptWhole
        // After the presenter, so that a dialog inside it asks first.
        let state = node.resolvedModifier as? DialogState ?? DialogState()
        node.resolvedModifier = state
        if engine.isRendering, let owner = engine.controller, owner.viewIfLoaded?.window != nil {
            let source = DialogSource(kind: kind, title: title, visibility: visibility, actions: actions, message: message)
            if !shown {
                state.refused = false
                if let controller = state.controller, !controller.closing, !controller.keptOpen {
                    closeForWrite(controller, engine: engine)
                }
            } else if let controller = state.controller {
                controller.keptOpen = false
                if !controller.closing {
                    let content = source.content(in: environment)
                    controller.enable(content.actions)
                    controller.show(EvaluationContext.evaluate(on: node) { content.fields.map(\.text.wrappedValue) })
                    if content.observers.count == state.observers.count {
                        for (previous, observer) in zip(state.observers, content.observers) {
                            if let call = observer.change(from: previous) { engine.enqueueUpdate(call) }
                        }
                    }
                    state.observers = content.observers
                }
            } else if !state.refused && !state.requested {
                state.requested = true
                node.removal = { [weak state] in state?.controller?.dismiss(animated: false) }
                engine.enqueueUpdate { [weak engine] in
                    guard let engine else { return }
                    present(source, from: owner, engine: engine, state: state, environment: environment)
                }
            }
        }
        let draw = result.draw
        result.draw = { rect, proposal in
            state.anchor = rect
            return draw(rect, proposal)
        }
        return result
    }

    // `waited`: the alert was asked for while a confirmation dialog was open, which code has closed.
    @MainActor private func present(_ source: DialogSource, from owner: UIViewController, engine: ViewEngine,
                                    state: DialogState, environment: EnvironmentValues, waited: Bool = false) {
        state.requested = false
        var root = owner
        while let parent = root.parent { root = parent }
        if let other = root.presentedViewController {
            if let dialog = other as? DialogController {
                // One that is closing is waited for; an open one keeps the screen.
                guard !dialog.closing else { return }
                state.refused = true
                if kind == .alert && dialog.kind == .confirmation {
                    dialog.afterClosing = { [weak engine] afterWrite in
                        state.refused = false
                        guard let engine else { return }
                        if afterWrite {
                            present(source, from: owner, engine: engine, state: state, environment: environment, waited: true)
                        }
                        engine.invalidate()
                    }
                }
            } else if let sheet = (other.viewIfLoaded as? HostingView)?.engine.presentation {
                // A sheet leaves for it; its closing asks for the next render.
                sheet.dismiss()
            } else {
                nashiUnimplemented("an alert over a controller that is no dialog and no sheet")
            }
            return
        }
        guard binding.wrappedValue, let window = owner.viewIfLoaded?.window else { return }
        let anchor = engine.host.map { $0.convert(state.anchor.isNull ? $0.bounds : state.anchor, to: window) }
        let content = source.content(in: environment)
        state.observers = content.observers
        let controller = DialogController(content: content, kind: kind,
                                          anchor: anchor ?? window.bounds, environment: environment)
        controller.choose = { [weak engine] controller, action in
            guard let engine, !controller.closing else { return }
            controller.closing = true
            action.run()
            binding.wrappedValue = false
            remove(controller, engine: engine, writes: 0)
        }
        controller.dismissOutside = { [weak engine] controller in
            guard let engine, !controller.closing else { return }
            controller.closing = true
            binding.wrappedValue = false
            remove(controller, engine: engine, writes: 0)
        }
        state.controller = controller
        controller.present(on: root)
        if waited {
            // It opens although its binding is written to false, twice.
            controller.keptOpen = true
            for _ in 0..<2 { binding.wrappedValue = false }
        }
    }

    // The binding was written to false by someone else: iOS writes it twice more as the dialog leaves.
    @MainActor private func closeForWrite(_ controller: DialogController, engine: ViewEngine) {
        controller.closing = true
        engine.enqueueUpdate { [weak engine] in
            guard let engine else { return }
            remove(controller, engine: engine, writes: 2)
        }
        engine.invalidate()
    }

    @MainActor private func remove(_ controller: DialogController, engine: ViewEngine, writes: Int) {
        let binding = binding
        controller.dismiss(animated: false) { [weak engine] in
            for _ in 0..<writes { binding.wrappedValue = false }
            controller.afterClosing?(writes > 0)
            engine?.invalidate()
        }
        engine.invalidate()
    }
}
