// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import ProbeKit

private enum Mode: String { case off, low, high }
private enum Level: Int { case one = 1, two, three }


@MainActor
func probe_SwiftUI_AppStorage_compile_optional_initializers(_ r: Recorder) {
    let reference: @MainActor (UserDefaults) -> Void = { store in
        let _: AppStorage<Bool?> = AppStorage("k")
        let _: AppStorage<Bool?> = AppStorage("k", store: store)
        let _: AppStorage<Int?> = AppStorage("k", store: nil)
        let _: AppStorage<Double?> = AppStorage("k", store: store)
        let _: AppStorage<String?> = AppStorage("k", store: store)
        let _: AppStorage<URL?> = AppStorage("k", store: store)
        let _: AppStorage<Data?> = AppStorage("k", store: store)
        let _: AppStorage<Date?> = AppStorage("k", store: store)
        let _: AppStorage<Level?> = AppStorage("k", store: store)
        let _: AppStorage<Mode?> = AppStorage("k", store: store)
    }
    _ = reference
    r.record("compiles", true)
}
