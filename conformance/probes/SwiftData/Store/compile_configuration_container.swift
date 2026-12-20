// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit

@Model
private final class Row {
    var value: Int = 0
    init() {}
}
@MainActor
func probe_SwiftData_Store_compile_configuration_container(_ r: Recorder) {
    let check: (ModelConfiguration, ModelContainer, Schema, URL, ModelContext) throws -> Void = { config, container, schema, url, context in
        _ = ModelConfiguration(isStoredInMemoryOnly: true)
        _ = ModelConfiguration(for: Row.self, isStoredInMemoryOnly: true)
        _ = ModelConfiguration(schema: schema, url: url)
        _ = config.debugDescription
        _ = config.url
        _ = config.allowsSave
        _ = config.isStoredInMemoryOnly
        _ = config.cloudKitContainerIdentifier
        _ = config.cloudKitDatabase
        _ = config.groupAppContainerIdentifier
        _ = config.groupContainer
        _ = config.schema
        _ = ModelConfiguration.CloudKitDatabase.none
        _ = ModelConfiguration.CloudKitDatabase.private("database")
        _ = ModelConfiguration.GroupContainer.none
        _ = ModelConfiguration.GroupContainer.identifier("group")
        _ = container == container
        _ = try ModelContainer(for: Row.self, configurations: config)
        _ = try ModelContainer(for: schema, configurations: config)
        _ = try ModelContainer(for: Row.self, configurations: config as any DataStoreConfiguration)
        _ = container.schema
        _ = container.migrationPlan
        container.deleteAllData()
        try container.erase()
        _ = ModelContext(container)
        _ = context == context
    }
    _ = check
    r.record("compiles", true)
}
