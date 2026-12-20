// SPDX-License-Identifier: Apache-2.0
import SwiftData
import ProbeKit

@MainActor
func probe_SwiftData_Store_compile_versioned_schema(_ r: Recorder) {
    let reference: (any VersionedSchema.Type) -> Schema = { Schema(versionedSchema: $0) }
    _ = reference
    r.record("compiles", true)
}
