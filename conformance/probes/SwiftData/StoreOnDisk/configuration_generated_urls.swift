// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit

@Model
private final class Row {
    var number: Int
    var label: String
    init(_ number: Int, _ label: String) {
        self.number = number
        self.label = label
    }
}

@MainActor
func probe_SwiftData_StoreOnDisk_configuration_generated_urls(_ r: Recorder) {
    let schema = Schema([Row.self])
    let home = URL(fileURLWithPath: NSHomeDirectory(), isDirectory: true).standardizedFileURL.path
    func describe(_ key: String, _ config: ModelConfiguration) {
        let parent = config.url.deletingLastPathComponent().standardizedFileURL.path
        r.record(key + ".name", config.name)
        r.record(key + ".file", config.url.isFileURL)
        r.record(key + ".directory", config.url.hasDirectoryPath)
        r.record(key + ".last", config.url.lastPathComponent)
        r.record(key + ".parent", parent.hasPrefix(home + "/") ? String(parent.dropFirst(home.count + 1)) : "outside home")
        r.record(key + ".locations", [parent == URL.applicationSupportDirectory.standardizedFileURL.path,
                               parent == URL.documentsDirectory.standardizedFileURL.path])
        r.record(key + ".id", config.id == config.url)
    }
    let names: [String?] = [nil, "", "stub", "two words", "dotted.name", "name.store", "naïve"]
    for (index, name) in names.enumerated() {
        describe(String(index), ModelConfiguration(name, schema: schema, isStoredInMemoryOnly: false))
    }
    describe("schemaNoGroup", ModelConfiguration("stub", schema: schema, isStoredInMemoryOnly: false, groupContainer: .none))
    describe("noGroup", ModelConfiguration("stub", isStoredInMemoryOnly: false, groupContainer: .none))
    describe("noSchema", ModelConfiguration("stub", isStoredInMemoryOnly: false))
    describe("boolean", ModelConfiguration(isStoredInMemoryOnly: false))
    describe("types", ModelConfiguration(for: Row.self, isStoredInMemoryOnly: false))
}
