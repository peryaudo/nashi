// SPDX-License-Identifier: Apache-2.0
import SwiftData
import ProbeKit

@Model
private final class BackingRow {
    var number: Int = 0
    var peer: BackingRow?
    var peers: [BackingRow] = []
    init() {}
}

private func check<P: PersistentModel, D: BackingData>(_ type: P.Type, _ backingType: D.Type) where D.Model == P {
    _ = D(for: type)
    let _: P.Root.Type = P.Root.self
}

@MainActor
func probe_SwiftData_Store_compile_relationship_backing(_ r: Recorder) {
    let checkValues: (BackingRow, BackingRow) -> Void = { row, other in
        let _: BackingRow? = row.getValue(forKey: \BackingRow.peer)
        let _: [BackingRow] = row.getValue(forKey: \BackingRow.peers)
        row.setValue(forKey: \BackingRow.peer, to: other)
        row.setValue(forKey: \BackingRow.peers, to: [other])
        let data = row.persistentBackingData
        let _: BackingRow? = data.getValue(forKey: \BackingRow.peer)
        let _: [BackingRow] = data.getValue(forKey: \BackingRow.peers)
        data.setValue(forKey: \BackingRow.peer, to: other)
        data.setValue(forKey: \BackingRow.peers, to: [other])
    }
    _ = checkValues
    r.record("compiles", true)
}
