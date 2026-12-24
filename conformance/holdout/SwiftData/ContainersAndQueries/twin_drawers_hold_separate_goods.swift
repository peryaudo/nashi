// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import SwiftUI
import ProbeKit

@Model
private final class Button {
    var rank: Int = 0
    init() {}
}

@Model
private final class Ribbon {
    var number: Int = 0
    init() {}
}

@MainActor
func probe_SwiftData_ContainersAndQueries_twin_drawers_hold_separate_goods(_ r: Recorder) {
    do {
        let left = ModelConfiguration("twin_drawers_hold_separate_goods_left", schema: Schema([Button.self]), isStoredInMemoryOnly: true)
        let right = ModelConfiguration("twin_drawers_hold_separate_goods_right", schema: Schema([Ribbon.self]), isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: Button.self, Ribbon.self, configurations: left, right)
        r.record("entities", container.schema.entities.map { $0.name }.sorted())
        r.record("configurationCount", container.configurations.count)
        let context = ModelContext(container)
        context.autosaveEnabled = false
        let first = Button()
        first.rank = 4
        let second = Ribbon()
        second.number = 9
        context.insert(first)
        context.insert(second)
        try context.save()
        let reader = ModelContext(container)
        r.record("firstValues", try reader.fetch(FetchDescriptor<Button>()).map { $0.rank })
        r.record("secondValues", try reader.fetch(FetchDescriptor<Ribbon>()).map { $0.number })
    } catch {
        r.record("error", true)
    }
}
