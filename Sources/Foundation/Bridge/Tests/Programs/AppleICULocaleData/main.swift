// SPDX-License-Identifier: Apache-2.0

import Foundation
import _FoundationICU

var checks = 0

func expect(_ actual: String?, _ expected: String?, _ context: String) {
    precondition(actual == expected, "\(context): expected \(String(reflecting: expected)), got \(String(reflecting: actual))")
    checks += 1
}

func pattern(_ locale: String, _ width: AppleICULocaleData.Width, _ unit: String, _ plural: String = "other") -> String? {
    AppleICULocaleData.unitPattern(locale: locale, width: width, category: "duration", unit: unit, plural: plural)
}

// Expected values come from the pinned unit bundles. The Italian narrow week and Marathi
// short and narrow second differ from those in the pinned Swift toolchain's ICU.
for (locale, unit, short, narrow, long) in [
    ("en", "hour", "{0} hr", "{0}h", "{0} hours"),
    ("it-IT", "week", "{0} sett.", "{0} sett.", "{0} settimane"),
    ("mr_IN", "second", "{0} से.", "{0}से.", "{0} सेकंद"),
] {
    expect(pattern(locale, .short, unit), short, "\(locale) short \(unit)")
    expect(pattern(locale, .narrow, unit), narrow, "\(locale) narrow \(unit)")
    expect(pattern(locale, .long, unit), long, "\(locale) long \(unit)")
}
expect(pattern("en_GB", .short, "hour"), "{0} hrs", "en_GB inherits from en_001")
expect(pattern("en", .long, "hour", "one"), "{0} hour", "English singular")
expect(pattern("zz_ZZ", .narrow, "hour"), "{0} h", "unknown locale uses root width alias")
expect(pattern("en", .long, "nonexistent"), nil, "missing unit")

func spellTwoAsTithi(using rules: String?) -> String? {
    var status = U_ZERO_ERROR
    let pattern = rules.map { Array($0.utf16) } ?? []
    let formatter = pattern.withUnsafeBufferPointer {
        swift_unum_open(rules == nil ? UNUM_SPELLOUT : UNUM_PATTERN_RULEBASED,
                        $0.baseAddress, Int32($0.count), "bn_BD", nil, &status)
    }
    guard let formatter, status.rawValue <= U_ZERO_ERROR.rawValue else {
        fatalError("could not open Bengali spellout formatter: \(status)")
    }
    defer { swift_unum_close(formatter) }
    status = U_ZERO_ERROR
    let ruleSet = Array("%spellout-tithi".utf16)
    ruleSet.withUnsafeBufferPointer {
        swift_unum_setTextAttribute(formatter, UNUM_DEFAULT_RULESET, $0.baseAddress, Int32($0.count), &status)
    }
    if status == U_ILLEGAL_ARGUMENT_ERROR { return nil }
    var buffer = [UInt16](repeating: 0, count: 64)
    let count = swift_unum_formatInt64(formatter, 2, &buffer, Int32(buffer.count), nil, &status)
    precondition(status.rawValue <= U_ZERO_ERROR.rawValue && count >= 0 && count < buffer.count,
                 "could not spell the number: \(status)")
    return String(decoding: buffer.prefix(Int(count)), as: UTF16.self)
}

// The Bengali bundle defines the tithi rule for 2.
guard let rules = AppleICULocaleData.spelloutRules(locale: "bn_BD") else {
    fatalError("missing Bengali spellout rules")
}
expect(spellTwoAsTithi(using: rules), "কৃষ্ণ দ্বিতীয়া", "Bengali tithi spellout of 2")
expect(spellTwoAsTithi(using: nil), nil, "the toolchain ICU lacks Bengali tithi rules")
// Values are from the pinned general locale bundles, including nested fallback and aliases.
expect(AppleICULocaleData.localeString(locale: "en_GB", path: "listPattern/standard/end"),
       "{0} and {1}", "British English list ending")
expect(AppleICULocaleData.localeString(locale: "en_GB", path: "listPattern/standard/2"),
       "{0} and {1}", "inherited British English pair")
expect(AppleICULocaleData.localeString(locale: "fr_FR", path: "NumberElements/latn/symbols/group"),
       "\u{202F}", "French grouping symbol")
expect(AppleICULocaleData.localeString(locale: "ar", path: "NumberElements/default"),
       "latn", "Arabic default numbering system")
expect(AppleICULocaleData.localeString(locale: "zz_ZZ", path: "listPattern/or-narrow/2"),
       "{0} or {1}", "root list alias")
expect(AppleICULocaleData.localeString(locale: "en", path: "listPattern/nonexistent"),
       nil, "missing list pattern")
print("checks: \(checks)")
