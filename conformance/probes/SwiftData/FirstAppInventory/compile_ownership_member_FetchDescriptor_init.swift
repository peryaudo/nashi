// SPDX-License-Identifier: Apache-2.0
import SwiftData
import ProbeKit
import Foundation

@MainActor
func probe_SwiftData_FirstAppInventory_compile_ownership_member_FetchDescriptor_init(_ r: Recorder) {
    func reference<Model: PersistentModel>(_ predicate: Foundation.Predicate<Model>) -> SwiftData.FetchDescriptor<Model> {
        SwiftData.FetchDescriptor<Model>(predicate: predicate)
    }
    r.record("compiles", true)
}
