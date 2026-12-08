// SPDX-License-Identifier: Apache-2.0
// The version of the character data the string class reads on the target. The goldens of A32
// (docs/spec/Foundation/NSString.md, N28) show the case mappings and `letters` of the scalars
// Unicode 16.0 added, and U+A7CE, which Unicode 17.0 added, unassigned. The standard library
// of the toolchain may hold a later version, so its properties are asked only for scalars of
// this version or before; a later one is taken as unassigned.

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

/// The scalars of age 16.0 or earlier that map to themselves for uppercase and titlecase in the
/// target's data but to another scalar in the standard library's of Unicode 17.0: U+A7D3 and
/// U+A7D5, whose partners U+A7D2 and U+A7D4 are of age 17.0. They are every case mapping that
/// differs between `Data/16` and `Data/17` of `UnicodeData.txt` and `SpecialCasing.txt` in
/// swiftlang/swift (`utils/gen-unicode-data`); the golden of `a37_age16_changed_case_sets`
/// (A37) records them unmapped.
private let unmappedForUpperOnTarget: Set<UInt32> = [0xA7D3, 0xA7D5]

/// Whether the target's data maps the scalar to itself for uppercase and titlecase where the
/// standard library of a later version gives a partner.
func keepsCaseForUpperOnTarget(_ scalar: Unicode.Scalar) -> Bool {
    unmappedForUpperOnTarget.contains(scalar.value)
}
