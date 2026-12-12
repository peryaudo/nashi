// SPDX-License-Identifier: Apache-2.0
// The forms the option `widthInsensitive` takes for one another. The table narrowForms, of the
// characters U+FF00 to U+FFEF, is in ThirdParty/ucd.

/// The character a halfwidth or fullwidth form stands for, or the character itself.
func narrowForm(_ scalar: UInt32) -> UInt32 {
    guard scalar >= 0xFF00 && scalar <= 0xFFEF, narrowForms[Int(scalar - 0xFF00)] != 0 else {
        return scalar
    }
    return UInt32(narrowForms[Int(scalar - 0xFF00)])
}
