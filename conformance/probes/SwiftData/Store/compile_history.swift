// SPDX-License-Identifier: Apache-2.0
import SwiftData
import ProbeKit

private func check<T: HistoryTransaction>(_ context: ModelContext, _ descriptor: HistoryDescriptor<T>) throws {
    _ = try context.fetchHistory(descriptor)
    try context.deleteHistory(descriptor)
}

@MainActor
func probe_SwiftData_Store_compile_history(_ r: Recorder) {
    r.record("compiles", true)
}
