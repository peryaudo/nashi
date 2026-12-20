// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit

@Model
private final class Row {
    var number: Int = 0
    init() {}
}

@MainActor
func probe_SwiftData_StoreOnDisk_compile_disk_entry_points(_ r: Recorder) {
    let construct: (Schema, URL) throws -> Void = { schema, url in
        let config = ModelConfiguration(nil, schema: schema, isStoredInMemoryOnly: false)
        let _: URL = config.url
        let _: URL = config.id
        _ = try ModelContainer(for: schema, configurations: [config])
        _ = try ModelContainer(for: schema, configurations: config)
        _ = try ModelContainer(for: Row.self, configurations: config)
        _ = ModelConfiguration(schema: schema, url: url)
    }
    _ = construct
    r.record("compiles", true)
}
