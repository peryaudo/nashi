// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit

private func makeDefault() -> Int { 19 }

@Model
private final class Row {
    var produced: Int = makeDefault()
    var optional: Int? = 23
    var absent: String? = nil
    var strings: [String] = ["inside", "outside"]
    var numbers: [Int] = []
    init() {}
}

@MainActor
func probe_SwiftData_Store_entity_expression_defaults(_ r: Recorder) {
    let schema = Schema([Row.self])
    guard let entity = schema.entity(for: Row.self) else {
        r.record("missingEntity", true)
        return
    }
    for attribute in entity.attributes.sorted(by: { $0.name < $1.name }) {
        let key = attribute.name
        r.record(key + ".hasDefault", attribute.defaultValue != nil)
        if let value = attribute.defaultValue as? Int {
            r.record(key + ".integer", value)
        } else if let value = attribute.defaultValue as? [String], key == "strings" {
            r.record(key + ".strings", value)
        } else if let value = attribute.defaultValue as? [Int], key == "numbers" {
            r.record(key + ".numbers", value)
        } else if let value = attribute.defaultValue {
            r.record(key + ".type", String(describing: type(of: value)))
        }
    }
}
