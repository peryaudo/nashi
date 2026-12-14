// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_LocalizedStrings_compile_resource_properties(_ r: Recorder) {
    typealias Resource = LocalizedStringResource
    func members(_ value: inout Resource, locale: Locale) {
        let key: String = value.key
        let fallback: String.LocalizationValue = value.defaultValue
        let table: String? = value.table
        let bundle: Resource.BundleDescription = value.bundle
        let incomingLocale: Locale = value.locale
        value.locale = locale
        _ = (key, fallback, table, bundle, incomingLocale)
    }
    func converted(_ value: any CustomLocalizedStringResourceConvertible) -> Resource {
        value.localizedStringResource
    }
    func acceptsResource<T: CustomLocalizedStringResourceConvertible & Codable & Equatable
        & ExpressibleByStringInterpolation & Sendable & SendableMetatype>(_: T.Type) {}
    func acceptsDescription<T: Sendable & SendableMetatype>(_: T.Type) {}
    let main: Resource.BundleDescription = .main
    let atURL: (URL) -> Resource.BundleDescription = Resource.BundleDescription.atURL
    let forClass: (AnyClass) -> Resource.BundleDescription = Resource.BundleDescription.forClass
    acceptsResource(Resource.self)
    acceptsDescription(Resource.BundleDescription.self)
    _ = (members, converted, main, atURL, forClass)
    r.record("compiled", true)
}
