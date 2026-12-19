// SPDX-License-Identifier: Apache-2.0
import SwiftData
import ProbeKit

@SwiftData.Model
private final class FirstAppOwnershipRelationship {
    @SwiftData.Relationship var children: [FirstAppOwnershipRelationship] = []

    init() {}
}

@MainActor
func probe_SwiftData_FirstAppInventory_compile_ownership_macro_Relationship(_ r: Recorder) {
    _ = FirstAppOwnershipRelationship.self
    r.record("compiles", true)
}
