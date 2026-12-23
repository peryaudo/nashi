<!-- SPDX-License-Identifier: Apache-2.0 -->
# Holdout notes: QuartzCore/CATransaction

## Ended the process

`quiet_orchard_flag_bridging` called `CATransaction.setValue(_:forKey:)` (a class method) inside `begin()` with
the string "0" under `kCATransactionDisableActions`, after setting numbers under the same key. The oracle
raised `NSInvalidArgumentException` (no `charValue` on the string) and ended the process. Precondition: the
value under that key is a number. The repaired probe sets numbers only; the public one-step-short probe is
`wrong_type_strings` (a string under the duration key).
