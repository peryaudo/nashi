// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit

@Model
private final class Row {
    var count: Int = 7
    var title: String = "default title"
    var optional: String?
    var assigned: Int
    @Attribute(originalName: "oldTitle") var renamed: String = "renamed default"
    init(_ assigned: Int) { self.assigned = assigned }
}

@MainActor
func probe_SwiftData_Store_entity_attribute_defaults(_ r: Recorder) {
    let schema = Schema([Row.self])
    guard let entity = schema.entity(for: Row.self) else {
        r.record("missingEntity", true)
        return
    }
    for attribute in entity.attributes.sorted(by: { $0.name < $1.name }) {
        r.record(attribute.name + ".originalName", attribute.originalName)
        r.record(attribute.name + ".hasDefault", attribute.defaultValue != nil)
        if let value = attribute.defaultValue as? Int {
            r.record(attribute.name + ".integerDefault", value)
        } else if let value = attribute.defaultValue as? String {
            r.record(attribute.name + ".stringDefault", value)
        } else if let value = attribute.defaultValue {
            r.record(attribute.name + ".defaultType", String(describing: type(of: value)))
        }
    }
}
