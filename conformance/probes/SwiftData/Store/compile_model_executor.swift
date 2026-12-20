// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit


@MainActor
func probe_SwiftData_Store_compile_model_executor(_ r: Recorder) {
    let check: (ModelContext, any ModelExecutor, any SerialModelExecutor, DefaultSerialModelExecutor) -> Void = { context, executor, serial, concrete in
        _ = DefaultSerialModelExecutor(modelContext: context)
        _ = executor.modelContext
        _ = serial.asUnownedSerialExecutor()
        _ = concrete.modelContext
        _ = concrete.asUnownedSerialExecutor()
    }
    _ = check
    r.record("compiles", true)
}
