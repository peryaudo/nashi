<!-- SPDX-License-Identifier: Apache-2.0 -->
# Security/GenericPasswords

Spec memo for `SecItemAdd`, `SecItemCopyMatching`, `SecItemUpdate` and `SecItemDelete` on items of the class generic
password. The oracle has answered the constants and no keychain call (see "Oracle run"); the rest is what the
documentation says and the choices under "Not probed".

## Sources

Read 2026-12-23, one page at a time, in their JSON form under `https://developer.apple.com/tutorials/data/documentation/...`.
`S` stands for `https://developer.apple.com/documentation/security`.

| Tag | Page |
|---|---|
| [add] | S/secitemadd(_:_:) |
| [copy] | S/secitemcopymatching(_:_:) |
| [update] | S/secitemupdate(_:_:) |
| [delete] | S/secitemdelete(_:) |
| [generic] | S/ksecclassgenericpassword |
| [duplicate] | S/errsecduplicateitem |
| [results] | S/item-return-result-keys, S/ksecreturndata, S/ksecreturnattributes, S/ksecreturnref, S/ksecreturnpersistentref |
| [limit] | S/ksecmatchlimit, S/ksecmatchlimitone, S/ksecmatchlimitall |
| [accessible] | S/ksecattraccessible, its values' pages, S/restricting-keychain-item-accessibility |
| [adding] | S/adding-a-password-to-the-keychain |
| [searching] | S/searching-for-keychain-items |
| [updating] | S/updating-and-deleting-keychain-items |
| [codes] | S/security-framework-result-codes |

The pages of `kSecClass`, `kSecAttrService`, `kSecAttrAccount`, `kSecValueData` and of the four `errSec` constants
were read too; each is the `url` of its entry. `OSStatus` has no page found; `CFBase.h` of Apple's
swift-corelibs-foundation defines it as `SInt32`
(https://github.com/swiftlang/swift-corelibs-foundation/blob/main/Sources/CoreFoundation/include/CFBase.h).

## Scope

The four functions, `OSStatus`, the four status constants, and the keys and values for class, service, account, data,
accessibility (five values that are not deprecated), match limit and the four return keys. The rest is in
[the gaps file](../../known-gaps/Security/GenericPasswords.md). No type is owned by the area.

## Documented behavior

### Dictionaries

- D1. A call takes a dictionary of the item's class, its attributes, search parameters and return keys [add] [copy].
- D2. The class is given under `kSecClass`; the same pair appears in later queries. Strings are the values of service and
  account; the value of `kSecValueData` is data, and it is the secret part of a password item. The more attributes a query
  gives, the narrower the result [copy] [generic].

### Primary key

- D3. The composite primary key of a generic password is access group, account, service and synchronizability. Adding an
  item that has the same values for all of them as a stored one gives `errSecDuplicateItem` [generic] [duplicate].
  Accessibility and data are not part of it [generic]. The area has one access group and no synchronizable items, so the key
  is (service, account).

### Add

- D4. `SecItemAdd` adds the item. With return keys it can give back a reference in `result`, formed as for a search;
  `result` may be `nil` [add] [adding].

### Search

- D5. A search that finds nothing gives `errSecItemNotFound`; a successful one gives `errSecSuccess` and the result
  [searching].
- D6. By default only the first match is returned [copy] [searching]. A limit number greater than 1 gives an array of at
  most that many; `kSecMatchLimitAll` gives all of them. Each element is shaped as the single result would be [searching]
  [results].
- D7. `kSecReturnData` alone: the data. `kSecReturnAttributes`, or more than one return type: a dictionary of the
  attributes by their keys, with the data under `kSecValueData` [results].
- D8. `kSecReturnData` cannot be combined with `kSecMatchLimitAll` for password items [copy] [searching]. The code is
  not given; see Q9.
- D9. A reference (`kSecReturnRef`) to an item is, depending on the class, a keychain object or `CFData`; a persistent
  reference is `CFData` that can be stored [results]. Which form a generic password has is Q7.

### Update

- D10. The query selects items; the second dictionary holds the new values of attributes and data. All matching items
  are modified. Return keys do not belong in the query, and only real attributes belong in the second dictionary
  [update] [updating].
- D11. Nothing matching gives `errSecItemNotFound` [updating].

### Delete

- D12. All matching items are deleted. Return keys do not belong in the query [delete]. The documented cleanup code
  accepts `errSecSuccess` and `errSecItemNotFound` [updating].

### Accessibility

- D13. An item added without an accessibility has that of `kSecAttrAccessibleWhenUnlocked` [accessible]. A value that
  ends in `ThisDeviceOnly` keeps the item from moving to another device. `WhenPasscodeSet…` items cannot be stored on a
  device without a passcode [accessible].

### Persistence and errors

- D14. An app reaches its own items; other apps do not, without a shared access group [copy] [searching].
- D15. Every function returns a result code; `errSecParam` is for parameters that are not valid [codes] and the page of
  the constant.

## On the target

- The store lives in the app's own data directory, below `Library` in `NSHomeDirectory()`, in a form of Nashi's own.
  It outlives the process: an item added by one launch is found by the next, and two apps do not see each other's items.
- Calls from several threads are safe.
- A class, key or value of a documented feature that the area lacks traps with the function and the key. What counts as
  a malformed query returns the code the oracle records; no other input succeeds silently.
- Accessibility has no effect beyond being stored, filtered and returned as the oracle records.

## Notes for the probes

The probes of this area run on the oracle in a host variant that may use the keychain (`oracle/README.md`, "The
keychain"; ADR-0321). Its keychain is emptied before each launch, and a launch of that variant runs one probe, so no
probe meets another's items, and no probe can see whether an item outlives its process. Each probe still uses a
service name of its own and deletes its items. Dates and other values that differ between runs are recorded as their
type only. A persistent reference is recorded as type and emptiness, not bytes. The access group of the host follows
from its bundle identifier and is not that of an app on the target: record whether a result has one and its type, not
its string. A host that cannot use the keychain (every call gives one code, also a plain add) says nothing about the
area: no such answer is a golden.

## Unspecified: confirm with a probe

At most 40 public probes for the area; one probe can record several of these.

- Q1. The strings of the 18 `kSec…` constants, and the numbers of the four `errSec…` constants. The 18 strings are a
  domain without a rule: record every one.
- Q2. The codes of: add of a new item; a second add of the same service and account with the same data, and with other
  data; does the failed add leave the old data or the new? Search, update and delete of a missing item; delete twice.
- Q3. Add with only the class; with no service; with no account; with empty strings. Is a second such add a duplicate,
  and does an absent account equal the empty string? How do the returned attributes show the absent ones (no key, empty
  string)?
- Q4. Are accounts, and services, that differ only in letter case two items or one? Does a query with the other case find
  the item?
- Q5. Add without `kSecValueData`, and with empty data: the code; then what a search with return data gives (success with
  no result, empty data, or a code; and in a returned dictionary, no key or empty data).
- Q6. The result for each of: no return key; data only; attributes only; data and attributes; a return key set to `false`
  only. For attributes, the whole set of keys, with each value's Swift type, and the values of those that do not vary.
  Is `kSecClass` among them? Is an access group or synchronizability among them, which the caller never gave?
- Q7. `kSecReturnRef` and `kSecReturnPersistentRef`, each alone and with data or attributes: code, type of the result,
  keys of a returned dictionary.
- Q8. What `result` holds after a failed call when it held something before (untouched or `nil`); a `nil` result pointer
  with return keys; the result of `SecItemAdd` with return keys (data, attributes, both) and without any.
- Q9. With two or more matches: no limit, `kSecMatchLimitOne`, `kSecMatchLimitAll`, numbers 1, 2 and larger than the
  count. Shape (single or array) of each, also with exactly one match. Which item is first, and the order of an array
  (order of adding, of the last change, or of the account names). `kSecMatchLimitAll` with `kSecReturnData`, with and
  without attributes; `kSecMatchLimitAll` with no return key.
- Q10. Does a query without service, or without account, or with only the class, match every item with the other
  attributes? Does `kSecValueData` in a search, update or delete query narrow the match, fail, or have no effect?
- Q11. Accessibility: the value returned for an item added without one; each of the five values added and returned
  (and the code of each add, `WhenPasscodeSet…` above all); two adds that differ only in it; a search, update and delete
  whose query names another accessibility than the item's; a string that is none of the values.
- Q12. Update: of data; of the account or service to a free pair; to a pair that another item has; of accessibility; with
  two matching items, data alone and account; with an empty second dictionary; with `kSecClass`, a return key or
  `kSecMatchLimit` in the second dictionary; with a return key or a limit in the query.
- Q13. Delete with several matches and no limit; with `kSecMatchLimitOne`; with a return key in the query.
- Q14. Malformed queries, for each of the four functions where it applies: an empty dictionary; no `kSecClass`; a class
  string that is no class; a key that is no key; a number where a string belongs; a string where data belongs; a match limit
  of 0, of a negative number, of a string that is no limit; a return key whose value is a string.
- Q15. Return keys given as `true` and as the number 1: same result?
- Q16. Does `Data` come back from `result` through `as? Data`, attributes through `as? [String: Any]` and an array through
  `as? [[String: Any]]`? (A compile probe and any value probe answer it together.)

## Oracle run

- Q1 is answered by `Security/GenericPasswords/constant_values`: `class`, `genp`, `svce`, `acct`, `v_Data`, `pdmn`;
  the accessibility values `ak`, `ck`, `aku`, `cku`, `akpu`; `m_Limit`, `m_LimitOne`, `m_LimitAll`; `r_Data`,
  `r_Attributes`, `r_Ref`, `r_PersistentRef`; `errSecSuccess` 0, `errSecItemNotFound` -25300,
  `errSecDuplicateItem` -25299, `errSecParam` -50.
- Q2–Q16 have no answer. The first recording was made by a host that may not use the keychain; nothing it gave for
  a keychain call is an answer of the area, and nothing here rests on it. All the probes are to be recorded again by
  the host variant of "Notes for the probes", before the rules of the target are settled. Until then every rule under
  "Not probed" is a choice, and a golden that contradicts it wins.

## Not probed

Each choice below holds until the named inputs are recorded.

- Persistence across two launches of one app and separation of two apps: D14 gives both; a probe runs in one process.
- Locked devices and passcodes.
- Status of malformed input (Q12, Q14): `errSecParam` for no class, a value of a wrong type, a match limit that is
  not a positive whole number or one of the two strings, a return key that is not `true`, `false`, 1 or 0, an
  accessibility string that is none of the five, a match limit in an add, `kSecReturnData` with
  `kSecMatchLimitAll`, a return key in an update or delete query, and an empty second dictionary of an update or
  one with the class, a return key or a limit.
- A class other than generic password, a key the area lacks, `kSecReturnRef` and `kSecReturnPersistentRef` set
  (Q7), `kSecValueData` in a search, update or delete query (Q10), and a match limit in an update or delete query
  (Q12, Q13): they trap, naming the function and the key.
- An absent service or account is not the empty string (Q3); a returned dictionary leaves it out, and also
  `kSecClass` (Q6). Accessibility is `ak` when none was given (D13).
- Strings are compared byte for byte, so letter case distinguishes (Q4). Query attributes, accessibility among
  them, narrow the match (Q11).
- An item added without data stores none: a search for its data succeeds and writes no result (Q5).
- `result` is left as it was after a failure and after a success with nothing to give (Q8).
- Several items are given in the order they were added (Q9).
- An update that would give two items one primary key gives `errSecDuplicateItem` and changes nothing (Q12).
