// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit

@Model
private final class Guest {
    var code: Int
    var nickname: String
    init(_ code: Int, _ nickname: String) {
        self.code = code
        self.nickname = nickname
    }
}

@MainActor
func probe_SwiftData_Store_mountain_cabin_guestbook(_ r: Recorder) {
    do {
        let schema = Schema([Guest.self])
        let config = ModelConfiguration("mountain_cabin_guestbook", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let writer = ModelContext(container)
        let visitor = ModelContext(container)
        let guest = Guest(8, "cedar")
        writer.insert(guest)
        try writer.save()
        let descriptor = FetchDescriptor<Guest>(predicate: #Predicate { $0.code == 8 })
        guard let copy = try visitor.fetch(descriptor).first else {
            r.record("missingInitial", true)
            return
        }
        copy.nickname = "birch"
        try visitor.save()
        r.record("visible", try writer.fetch(descriptor).map { $0.nickname })
        guest.code = 9
        try writer.save()
        let reader = ModelContext(container)
        let result = try reader.fetch(FetchDescriptor<Guest>(sortBy: [SortDescriptor(\Guest.code)]))
        r.record("codes", result.map { $0.code })
        r.record("nicknames", result.map { $0.nickname })
        r.record("sameIdentifier", result.first?.persistentModelID == guest.persistentModelID)
    } catch {
        r.record("error", String(describing: type(of: error)))
    }
}
