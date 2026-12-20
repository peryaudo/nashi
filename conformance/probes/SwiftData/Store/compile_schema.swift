// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit

@Model
private final class Row {
    var value: Int = 0
    init() {}
}
@MainActor
func probe_SwiftData_Store_compile_schema(_ r: Recorder) {
    let check: (Schema, Schema.Version, Schema.Entity, any Decoder, any Encoder, URL) throws -> Void = { schema, version, entity, decoder, encoder, url in
        _ = Schema()
        _ = Schema(entity, version: version)
        _ = Schema(Row.self, version: version)
        _ = try Schema(from: decoder)
        try schema.encode(to: encoder)
        try schema.save(to: url)
        _ = try Schema.load(from: url)
        _ = schema.debugDescription
        _ = schema.entities
        _ = schema.entitiesByName
        _ = schema.version
        _ = schema.encodingVersion
        _ = Schema.schemaEncodingVersion
        _ = schema.entity(for: Row.self)
        _ = Schema.entityName(for: Row.self)
        _ = schema == schema
        var hasher = Hasher()
        schema.hash(into: &hasher)
        _ = try Schema.Version(from: decoder)
        try version.encode(to: encoder)
        version.hash(into: &hasher)
        _ = version == version
        _ = version < version
        _ = version.description
        _ = [version.major, version.minor, version.patch]
    }
    _ = check
    r.record("compiles", true)
}
