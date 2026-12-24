// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import SwiftUI
import ProbeKit

private enum Almanac: VersionedSchema {
    static var versionIdentifier: Schema.Version { Schema.Version(4, 2, 1) }
    static var models: [any PersistentModel.Type] { [Harvest.self, Grove.self] }

    @Model
    final class Harvest {
        var label: String
        init(_ label: String) { self.label = label }
    }

    @Model
    final class Grove {
        var amount: Int
        init(_ amount: Int) { self.amount = amount }
    }
}

@MainActor
func probe_SwiftData_ContainersAndQueries_orchard_almanac_third_printing(_ r: Recorder) {
    let schema = Schema(versionedSchema: Almanac.self)
    r.record("version", [schema.version.major, schema.version.minor, schema.version.patch])
    r.record("entities", schema.entities.map { $0.name }.sorted())
    do {
        let configuration = ModelConfiguration("orchard_almanac_third_printing", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [configuration])
        do {
            let context = ModelContext(container)
            context.autosaveEnabled = false
            context.insert(Almanac.Harvest("alpha"))
            context.insert(Almanac.Grove(7))
            try context.save()
            let reader = ModelContext(container)
            r.record("labels", try reader.fetch(FetchDescriptor<Almanac.Harvest>()).map { $0.label })
            r.record("amounts", try reader.fetch(FetchDescriptor<Almanac.Grove>()).map { $0.amount })
            r.record("containerEntities", container.schema.entities.map { $0.name }.sorted())
        }
    } catch {
        r.record("error", true)
    }
}
