// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit

@Model
private final class Included {
    var value: Int = 1
    init() {}
}

@Model
private final class OutsideConfiguration {
    var value: Int = 2
    init() {}
}

@MainActor
func probe_SwiftData_Store_configuration_missing_model_setup(_ r: Recorder) {
    let schema = Schema([Included.self, OutsideConfiguration.self])
    let config = ModelConfiguration("configuration_missing_model_setup", schema: Schema([Included.self]), isStoredInMemoryOnly: true)
    do {
        let container = try ModelContainer(for: schema, configurations: [config])
        r.record("containerIncludes", container.schema.entity(for: OutsideConfiguration.self) != nil)
        r.record("configurationIncludes", container.configurations.contains { $0.schema?.entity(for: OutsideConfiguration.self) != nil })
        r.record("configurationCount", container.configurations.count)
    } catch {
        let nsError = error as NSError
        r.record("errorType", String(describing: type(of: error)))
        r.record("errorDomain", nsError.domain)
        r.record("errorCode", nsError.code)
    }
}
