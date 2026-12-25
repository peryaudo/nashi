// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import ProbeKit


private struct Holder: View {
    @AppStorage("k") var count = 0
    @AppStorage("o") var name: String?
    var body: some View {
        let _: Int = count
        let _: Binding<Int> = $count
        let _: String? = name
        let _: Binding<String?> = $name
        return Color.clear
    }
}

private func useOutsideMainActor(_ store: UserDefaults) {
    let property = AppStorage(wrappedValue: 0, "k", store: store)
    let value: Int = property.wrappedValue
    property.wrappedValue = value
    let _: Binding<Int> = property.projectedValue
}

@MainActor
func probe_SwiftUI_AppStorage_compile_members(_ r: Recorder) {
    let reference: @MainActor () -> Void = {
        let _: any View = Holder()
    }
    _ = reference
    _ = useOutsideMainActor
    r.record("compiles", true)
}
