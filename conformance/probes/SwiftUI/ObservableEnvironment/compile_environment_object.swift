// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import ProbeKit

@Observable private final class Model {
    var name = "a"
}

private struct Readers: View {
    @Environment(Model.self) private var required
    @Environment(Model.self) private var optional: Model?
    var body: some View { Text(required.name + (optional?.name ?? "")) }
}

@MainActor
func probe_SwiftUI_ObservableEnvironment_compile_environment_object(_ r: Recorder) {
    let reference: @MainActor () -> Void = {
        let model = Model()
        let _: any View = Readers().environment(model)
        let _: any View = Readers().environment(nil as Model?)
        let _: any Scene = WindowGroup { EmptyView() }.environment(model)
        let _: any Scene = WindowGroup { EmptyView() }.environment(nil as Model?)
        let _: Environment<Model> = Environment(Model.self)
        let _: Environment<Model?> = Environment(Model.self)
    }
    _ = reference
    r.record("compiles", true)
}
