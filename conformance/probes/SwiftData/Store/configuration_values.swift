// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit


@MainActor
func probe_SwiftData_Store_configuration_values(_ r: Recorder) {
    let names: [String?] = [nil, "", "stub"]
    let configs = names.map { ModelConfiguration($0, schema: nil, isStoredInMemoryOnly: true, allowsSave: true, groupContainer: .none, cloudKitDatabase: .none) }
    for (index, config) in (configs + [ModelConfiguration(isStoredInMemoryOnly: true)]).enumerated() {
        r.record("name" + String(index), config.name)
        r.record("flags" + String(index), [config.isStoredInMemoryOnly, config.allowsSave, config.schema == nil])
        r.record("nullURL" + String(index), config.url.path == "/dev/null")
        r.record("component" + String(index), config.url.lastPathComponent)
    }
    r.record("equal", configs[2] == ModelConfiguration("stub", schema: nil, isStoredInMemoryOnly: true, allowsSave: true, groupContainer: .none, cloudKitDatabase: .none))
    r.record("different", configs[2] == configs[1])
}
