// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import ProbeKit

@Observable private final class Model {
    var name = "a"
}

private struct Child: View {
    @Bindable var model: Model
    var body: some View { TextField("t", text: $model.name) }
}

private struct Parent: View {
    @Bindable var model: Model
    var body: some View {
        @Bindable var local = model
        return VStack {
            Child(model: model)
            TextField("t", text: $local.name)
            Child(model: $model.wrappedValue)
        }
    }
}

private struct Forwarder: View {
    @Bindable var model: Model
    var body: some View { Child(model: _model.projectedValue.wrappedValue) }
}

@MainActor
func probe_SwiftUI_ObservableEnvironment_compile_Bindable(_ r: Recorder) {
    let reference: @MainActor () -> Void = {
        let model = Model()
        var first = Bindable(model)
        let second = Bindable(wrappedValue: model)
        let third = Bindable(projectedValue: first)
        let fourth: Bindable<Model> = second.projectedValue
        first.wrappedValue = Model()
        let _: Model = third.wrappedValue
        let _: Binding<String> = fourth.name
        let _: Binding<String> = first[dynamicMember: \Model.name]
        let _: any View = Parent(model: model)
        let _: any View = Forwarder(model: model)
    }
    _ = reference
    r.record("compiles", true)
}
