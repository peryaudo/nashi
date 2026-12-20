// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit

@Model
private final class Rack {
    var code: Int
    @Relationship(inverse: \Box.rack) var boxes: [Box] = []
    init(_ code: Int) { self.code = code }
}

@Model
private final class Box {
    var code: Int
    var rack: Rack?
    init(_ code: Int) { self.code = code }
}

@MainActor
func probe_SwiftData_Store_relationship_sequential_contexts(_ r: Recorder) {
    do {
        let schema = Schema([Rack.self, Box.self])
        let config = ModelConfiguration("relationship_sequential_contexts", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let first = ModelContext(container)
        let second = ModelContext(container)
        let origin = Rack(1)
        let destination = Rack(2)
        origin.boxes.append(Box(10))
        first.insert(origin)
        first.insert(destination)
        try first.save()
        let racks = FetchDescriptor<Rack>(sortBy: [SortDescriptor(\Rack.code)])
        let boxes = FetchDescriptor<Box>(sortBy: [SortDescriptor(\Box.code)])
        let copies = try second.fetch(racks)
        let children = try second.fetch(boxes)
        guard copies.count == 2, let child = children.first else {
            r.record("initialCounts", [copies.count, children.count])
            return
        }
        r.record("localInverse", child.rack === copies[0] && copies[0].boxes.first === child)
        child.rack = copies[1]
        r.record("movedMembership", copies.map { $0.boxes.map { $0.code }.sorted() })
        r.record("movedInverse", child.rack === copies[1])
        try second.save()
        let fresh = ModelContext(container)
        let storedRacks = try fresh.fetch(racks)
        let storedBoxes = try fresh.fetch(boxes)
        r.record("storedMembership", storedRacks.map { $0.boxes.map { $0.code }.sorted() })
        r.record("storedParents", storedBoxes.map { $0.rack?.code })
        r.record("storedInverse", storedRacks.last?.boxes.first === storedBoxes.first && storedBoxes.first?.rack === storedRacks.last)
    } catch {
        r.record("error", String(describing: type(of: error)))
    }
}
