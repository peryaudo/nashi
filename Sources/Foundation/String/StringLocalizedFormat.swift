// SPDX-License-Identifier: Apache-2.0
// Spec: docs/spec/Foundation/LocalizedStrings.md (plural formats of `.stringsdict` tables).

import FoundationEssentials
internal import Synchronization
internal import _FoundationICU

extension String {
    public static func localizedStringWithFormat(_ format: String, _ arguments: any CVarArg...) -> String {
        filled(format, from: arguments, locale: .current)
    }
}

struct LocalizedPluralFormat: Hashable, Sendable {
    struct Rule: Hashable, Sendable {
        let valueType: String
        let forms: [String: String]

        var argumentKind: String.FormatArgument {
            switch valueType.last {
            case "f", "F", "e", "E", "g", "G", "a", "A": return .floating
            default: return .integerOrPointer
            }
        }

        func pattern(for word: Int, locale: Locale) -> String? {
            let decimal: String
            switch argumentKind {
            case .floating:
                let value = Double(bitPattern: UInt64(UInt(bitPattern: word)))
                if value == 0, let zero = forms["zero"] { return zero }
                guard value.isFinite else { return forms["other"] }
                decimal = String(value)
            default:
                let signed = !["u", "o", "x", "X", "U", "O"].contains(valueType.last)
                let modifier = Array(valueType.dropLast().utf8)
                let value = String.integer(signed: signed, modifier: modifier, word: word)
                if value == 0, let zero = forms["zero"] { return zero }
                decimal = signed ? String(value) : String(UInt64(bitPattern: value))
            }
            let category = LocalizedPluralFormat.category(for: decimal, locale: locale)
            return category.flatMap { forms[$0] } ?? forms["other"]
        }
    }

    private struct Registry: Sendable {
        var strings: [LocalizedPluralFormat: String] = [:]
        var formats: [UInt: LocalizedPluralFormat] = [:]
    }

    private static let registry = Mutex(Registry())
    private let utf8: [UInt8]
    let rules: [String: Rule]

    static func register(_ text: String, dictionary: [String: Any]) -> String {
        let rules = dictionary.compactMapValues { entry -> Rule? in
            guard let variable = entry as? [String: Any],
                  variable["NSStringFormatSpecTypeKey"] as? String == "NSStringPluralRuleType",
                  let type = variable["NSStringFormatValueTypeKey"] as? String, !type.isEmpty else { return nil }
            let categories = ["zero", "one", "two", "few", "many", "other"]
            let forms = variable.filter { categories.contains($0.key) }.compactMapValues { $0 as? String }
            return Rule(valueType: type, forms: forms)
        }
        guard !rules.isEmpty else { return text }
        let format = Self(utf8: Array(text.utf8), rules: rules)
        return registry.withLock { registry in
            if let existing = registry.strings[format] { return existing }

            // Own contiguous storage even for short strings. Keeping it alive makes the
            // buffer address an identity distinct from equal literals or other table entries.
            var result = String()
            result.reserveCapacity(Swift.max(32, text.utf8.count))
            result.append(contentsOf: text)
            guard let address = storageAddress(of: result) else { return text }
            registry.strings[format] = result
            registry.formats[address] = format
            return result
        }
    }

    static func lookup(_ text: String) -> Self? {
        guard let address = storageAddress(of: text) else { return nil }
        return registry.withLock { $0.formats[address] }
    }

    private static func storageAddress(of text: String) -> UInt? {
        text.utf8.withContiguousStorageIfAvailable { buffer in
            buffer.baseAddress.map { UInt(bitPattern: $0) }
        } ?? nil
    }

    private static func category(for decimal: String, locale: Locale) -> String? {
        let skeleton = Array("precision-unlimited".utf16)
        var status = U_ZERO_ERROR
        guard let formatter = swift_unumf_openForSkeletonAndLocale(
            skeleton, Int32(skeleton.count), locale.identifier, &status
        ) else { return nil }
        defer { swift_unumf_close(formatter) }
        guard let result = swift_unumf_openResult(&status) else { return nil }
        defer { swift_unumf_closeResult(result) }
        swift_unumf_formatDecimal(formatter, decimal, Int32(decimal.utf8.count), result, &status)
        guard let rules = swift_uplrules_open(locale.identifier, &status) else { return nil }
        defer { swift_uplrules_close(rules) }
        var category = [UInt16](repeating: 0, count: 8)
        let length = swift_uplrules_selectFormatted(rules, result, &category, Int32(category.count), &status)
        guard status.rawValue <= 0, length > 0, length <= category.count else { return nil }
        return String(decoding: category.prefix(Int(length)), as: UTF16.self)
    }
}
