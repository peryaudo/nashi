// SPDX-License-Identifier: Apache-2.0
import SwiftData
import ProbeKit
import SwiftUI

@SwiftData.Model
private final class InventoryConformanceModel {
    var value: Int = 0

    init() {}
}

@MainActor
func probe_SwiftData_FirstAppInventory_compile_conformances_FirstApp(_ r: Recorder) {
    func acceptsHashable<T: Hashable>(_ type: T.Type) {}
    func acceptsConfiguration<T: DataStoreConfiguration>(_ type: T.Type) {}
    func acceptsDynamicProperty<T: DynamicProperty>(_ type: T.Type) {}
    acceptsHashable(ModelConfiguration.self)
    acceptsConfiguration(ModelConfiguration.self)
    acceptsDynamicProperty(SwiftData.Query<InventoryConformanceModel, [InventoryConformanceModel]>.self)
    r.record("compiles", true)
}
