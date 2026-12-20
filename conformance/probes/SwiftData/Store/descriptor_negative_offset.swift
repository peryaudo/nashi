// SPDX-License-Identifier: Apache-2.0
import SwiftData
import ProbeKit

@Model
private final class Row {
    var value: Int = 0
    init() {}
}

@MainActor
func probe_SwiftData_Store_descriptor_negative_offset(_ r: Recorder) {
    var descriptor = FetchDescriptor<Row>()
    descriptor.fetchLimit = 2
    descriptor.fetchOffset = -1
    r.record("offset", descriptor.fetchOffset)
}
