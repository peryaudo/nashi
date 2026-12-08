// SPDX-License-Identifier: Apache-2.0
// The version of the character data the string class reads on the target. The goldens of A32
// (docs/spec/Foundation/NSString.md, N28) show the case mappings and `letters` of the scalars
// Unicode 16.0 added, and U+A7CE, which Unicode 17.0 added, unassigned. The standard library
// of the toolchain may hold a later version, so its properties are asked only for scalars of
// this version or before; a later one is taken as unassigned. A mapping of an earlier scalar
// that gives a later one is not the target's either: the golden of
// `a37_age16_changed_case_sets` (A37, O-X) records U+A7D3 and U+A7D5 kept for uppercase and
// titlecase, where Unicode 17.0 maps them to U+A7D2 and U+A7D4. The other properties 17.0
// changed for earlier scalars are those of the rest of A37, whose goldens Nashi matches.

private let targetUnicodeVersion = (major: 16, minor: 0)

/// Whether the scalar is a character the target's data assigns.
func isAssignedOnTarget(_ scalar: Unicode.Scalar) -> Bool {
    guard let age = scalar.properties.age else {
        return false
    }
    return age.major < targetUnicodeVersion.major
        || (age.major == targetUnicodeVersion.major && age.minor <= targetUnicodeVersion.minor)
}

/// The scalar of the value when the target's data assigns it; nil for a surrogate, a value
/// beyond the code space or a character it leaves unassigned.
func assignedScalar(_ value: UInt32) -> Unicode.Scalar? {
    guard let scalar = Unicode.Scalar(value), isAssignedOnTarget(scalar) else {
        return nil
    }
    return scalar
}

/// The standard library's mapping of an assigned scalar when every scalar of it is assigned on
/// the target too; nil where the mapping reaches a later scalar, which the target's data cannot
/// give, so that the scalar maps to itself there.
func mappingOnTarget(_ mapped: String) -> String? {
    mapped.unicodeScalars.allSatisfy(isAssignedOnTarget) ? mapped : nil
}

/// The letters of the target's data stop short of the standard library's for the scalars of
/// version 16.0: of the 5185 that version added, which the goldens of A38 record whole (O-Y),
/// the Todhri letters U+105C0 to U+105F3 alone are in no set (`a38_age16_897_to_1378C`).
private let lettersAddedIn16LeftOut: ClosedRange<UInt32> = 0x105C0...0x105F3

/// Whether `letters` of the target leaves out a scalar the standard library holds a letter.
func isLetterLeftOutOnTarget(_ scalar: UInt32) -> Bool {
    lettersAddedIn16LeftOut.contains(scalar)
}
