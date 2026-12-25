// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import ProbeKit

private enum Mode: String { case off, low, high }
private enum Level: Int { case one = 1, two, three }


@MainActor
func probe_SwiftUI_AppStorage_compile_value_initializers(_ r: Recorder) {
    let reference: @MainActor (UserDefaults) -> Void = { store in
        let _: AppStorage<Bool> = AppStorage(wrappedValue: true, "k")
        let _: AppStorage<Bool> = AppStorage(wrappedValue: true, "k", store: store)
        let _: AppStorage<Int> = AppStorage(wrappedValue: 1, "k", store: nil)
        let _: AppStorage<Double> = AppStorage(wrappedValue: 1.5, "k", store: store)
        let _: AppStorage<String> = AppStorage(wrappedValue: "a", "k", store: store)
        let _: AppStorage<URL> = AppStorage(wrappedValue: URL(string: "https://example.com")!, "k", store: store)
        let _: AppStorage<Data> = AppStorage(wrappedValue: Data(), "k", store: store)
        let _: AppStorage<Date> = AppStorage(wrappedValue: Date(timeIntervalSinceReferenceDate: 0), "k", store: store)
        let _: AppStorage<Level> = AppStorage(wrappedValue: Level.one, "k", store: store)
        let _: AppStorage<Mode> = AppStorage(wrappedValue: Mode.off, "k", store: store)
    }
    _ = reference
    r.record("compiles", true)
}
