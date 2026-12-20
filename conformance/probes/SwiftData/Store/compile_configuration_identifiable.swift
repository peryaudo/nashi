// SPDX-License-Identifier: Apache-2.0
import SwiftData
import ProbeKit

private func identifier<T: Identifiable>(_ value: T) -> T.ID {
    value.id
}

@MainActor
func probe_SwiftData_Store_compile_configuration_identifiable(_ r: Recorder) {
    let reference: (ModelConfiguration) -> ModelConfiguration.ID = { configuration in
        let value = identifier(configuration)
        let _: ModelConfiguration.ID = configuration.id
        _ = value == configuration.id
        return value
    }
    _ = reference
    r.record("compiles", true)
}
