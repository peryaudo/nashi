// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit

@MainActor
func probe_SwiftData_Store_identifier_factory_uri_components(_ r: Recorder) {
    do {
        let identifier = try PersistentIdentifier.identifier(for: "store", entityName: "Row", primaryKey: 12)
        let data = try JSONEncoder().encode(identifier)
        let root = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        let fields = root?["implementation"] as? [String: Any]
        guard let representation = fields?["uriRepresentation"] as? String,
              let components = URLComponents(string: representation) else {
            r.record("hasURIComponents", false)
            return
        }
        r.record("hasURIComponents", true)
        r.record("scheme", components.scheme)
        r.record("host", components.host)
        r.record("port", components.port)
        r.record("leadingSlash", components.path.hasPrefix("/"))
        r.record("pathComponents", components.path.split(separator: "/").map(String.init))
        r.record("queryNames", components.queryItems?.map { $0.name }.sorted())
        r.record("hasFragment", components.fragment != nil)
        r.record("hasUserInfo", components.user != nil || components.password != nil)
    } catch {
        r.record("error", String(describing: type(of: error)))
    }
}
