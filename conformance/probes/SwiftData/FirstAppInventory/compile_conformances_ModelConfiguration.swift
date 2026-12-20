// SPDX-License-Identifier: Apache-2.0
import SwiftData
import ProbeKit

@MainActor
func probe_SwiftData_FirstAppInventory_compile_conformances_ModelConfiguration(_ r: Recorder) {
    func acceptsHashable<T: Hashable>(_ type: T.Type) {}
    func acceptsConfiguration<T: DataStoreConfiguration>(_ type: T.Type) {}
    acceptsHashable(ModelConfiguration.self)
    acceptsConfiguration(ModelConfiguration.self)
    r.record("compiles", true)
}
