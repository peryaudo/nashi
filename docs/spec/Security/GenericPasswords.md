<!-- SPDX-License-Identifier: Apache-2.0 -->
# Security/GenericPasswords

Spec memo for `SecItemAdd`, `SecItemCopyMatching`, `SecItemUpdate` and `SecItemDelete` on items of the class generic
password. What the documentation says is below, what the simulator answers is under "Oracle run", and the choices
where neither decides are under "Not probed". Where the two disagree, the simulator holds.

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

## Apple's published source

`apple-oss-distributions/Security` (https://github.com/apple-oss-distributions/Security, `main`, read 2026-12-23):

- `keychain/securityd/SecItemSchema.c`: in the generic password table, account and service are part of the primary key,
  and the database holds the SHA-1 of their values.
- `keychain/securityd/SecDbItem.c`: both take a string, data or a number. What is hashed is
  the UTF-8 of a string, the data itself, and the four bytes of a number's `SInt32` value; the value is given back with
  the type it came with.
- `OSX/sec/Security/SecItemConstants.c`: the strings of the classes, attributes and keys the area does not declare.

## On the target

- The store lives in the app's own data directory, `Library/Nashi/Keychain.plist` below `NSHomeDirectory()`, in a form
  of Nashi's own. It outlives the process, and apps with data directories of their own do not see each other's items
  (`Sources/UIKit/Tests/KeychainStoreTests.swift`).
- Calls from several threads are safe.
- A class, attribute or search key that Apple's source names and the area lacks traps with the function and the key.
- Accessibility has no effect beyond being stored, filtered and returned.
- Creation and modification dates are those of `Date()`; only their type is recorded.
- What `sha1`, `accc`, `agrp` and `UUID` hold, and the bytes of a persistent reference, are Nashi's own: the oracle
  records their types alone. `agrp` is the bundle identifier, the app's own access group.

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
- Q17. The `sha1` of a result: its length, whether two items with equal data differ in it, and whether an update of the
  data or of the account changes it (`return_attributes_only`).

## Oracle run

Recorded by the host variant of "Notes for the probes". The probe names are those of `Security/GenericPasswords`.

- Q1 `constant_values`: `class`, `genp`, `svce`, `acct`, `v_Data`, `pdmn`; the accessibility values `ak`, `ck`, `aku`,
  `cku`, `akpu`; `m_Limit`, `m_LimitOne`, `m_LimitAll`; `r_Data`, `r_Attributes`, `r_Ref`, `r_PersistentRef`;
  `errSecSuccess` 0, `errSecItemNotFound` -25300, `errSecDuplicateItem` -25299, `errSecParam` -50.
- Q2 `missing_item`, `add_second_same_keys`: search, update and delete of nothing give -25300; a second add of the same
  service and account gives -25299 and leaves the old data.
- Q3 `add_class_only`, `add_absent_service_or_account`: an absent service or account is the empty string.
- Q4 `letter_case`: letter case distinguishes.
- Q5 `add_without_data`, `add_empty_data`: without data, a search for data succeeds with no result, and a returned
  dictionary has no `v_Data`; empty data is kept as empty data.
- Q6 `return_attributes_only`, `return_data_and_attributes`, `add_with_return_keys`: a search gives `accc`, `acct`,
  `agrp`, `cdat`, `mdat`, `musr` (empty data), `pdmn`, `sha1` (data), `svce`, `sync` 0 and `tomb` 0, without the class;
  an add gives the same without `accc`, `musr` and `tomb`. `return_no_key`: no return key, or `false`, gives no result.
- Q7 `return_ref`: a reference alone gives no result (the documentation, D9, says a reference comes back); with data or
  attributes it gives the search's attributes with `class`, `UUID` and `v_Data`. `return_persistent_ref`: alone, data;
  with data, every attribute, `v_Data` and `v_PersistentRef`, `accc` being data; with attributes, the attributes and
  `v_PersistentRef`.
- Q8 `result_after_failure`, `add_with_return_keys`: `result` is untouched after a failure and after a success with
  nothing to give; a `nil` pointer is taken; an add with no return key gives nothing.
- Q9 `match_limit_shapes`, `match_limit_single_item`, `match_order_after_update`: no limit, one and 1 give one item,
  all and larger numbers an array, also of one. The order is not that of adding or changing: it is that of the SHA-1
  of the account, as the schema's index gives it; one account under five services comes in the order of adding
  (`match_order_after_update`). `match_all_with_data`: all with return data works, which D8 says it does not; all with
  no return key gives an empty array. With all over an item with data and one without, return data gives one element,
  attributes two, persistent reference two, reference an empty array. It also asks with the item without
  data first (`bare_first`) and between two others (`bare_between`): for data alone, that item is left out
  wherever it stands, and the items after it still come; with attributes, or data with a reference or a
  persistent reference, it stays, without `v_Data`. A number limit counts items before any is left out: 2
  over an item with data, one without and one with data gives one element (all and -1 give two, -2 and -5 one). Where no
  item taken has data (`none_data_*` with all, -1, 2, -2 and -5; `late_data_two`, 2 over two without and then one
  with), data alone gives 0 and an empty array.
- Q10 `query_breadth`, `value_data_in_query`: a query matches on what it names; `v_Data` in a search, update or delete
  query has no effect, which D2's narrowing does not hold for.
- Q11 `accessibility_default`, `accessibility_values`, `accessibility_mismatch`, `accessibility_unknown_string`: `ak`
  when none is given; all five are stored and returned; it is no part of the key; a query narrows by it; another string
  gives -50.
- Q12 `update_item`, `update_to_taken_pair`, `update_several_items`, `update_second_dictionary`,
  `update_query_with_extras`: a taken pair gives -25299, renaming to itself 0; with several matches the items are changed
  one by one, and those before the duplicate keep the change (D10 says all are modified); an empty second dictionary
  gives 0; the class, a return key or a limit in it -25303; a return key or a limit in the query -50.
- Q13 `delete_several_items`: all matches go; a limit gives -50; a return key is ignored, which D12 says does not belong.
- Q14 `malformed_missing_class`, `malformed_unknown_class_or_key`, `malformed_value_types`,
  `malformed_limit_or_return_value`: no class -50; a string that is no class -25306; a key that is no key -50, in an
  update's second dictionary -25303; data that is no data -50. Account and service may be numbers or data (D2 says
  strings), and data matches a string of the same bytes. A limit of 0 finds nothing (-25300), -1 all, another string -50; a delete with limit 0 -50; a return key that is a string -50.
  Other negative numbers do not mean all (`match_all_with_data`, `negative_two` and `negative_five`): -2 and -5
  give an array of the first item in search order alone, for data without it when it has none.
- Q15 `return_keys_as_numbers`: a number is no return key: 1, 0 and 2 give -50.
- Q16 `search_result_casts`: the three casts work.
- Q17 `return_attributes_only`: `sha1` has 20 bytes, differs between items with equal data, and changes with an update
  of the data or of the account.
- References of an add, `add_with_return_keys`: a reference alone gives nothing; with data or attributes, the add's
  attributes with `class` and `v_Data`, without `UUID`; a persistent reference alone, data; with data, `v_Data` and
  `v_PersistentRef` alone; with attributes, the attributes and `v_PersistentRef`; both references, the attributes
  with `class`, `v_Data` and `v_PersistentRef`.
- References of a search, `return_persistent_ref`: with data and attributes, the attributes, `v_Data` and
  `v_PersistentRef`, `accc` not data; both references, every attribute with `class`, `UUID`, `v_Data`,
  `v_PersistentRef` and `persistref`; both and data, the same without `persistref`.
- Every set of the four return keys, `add_with_return_keys` and `return_persistent_ref`: each gives 0, also with a
  `nil` pointer. In an add, any set with both references gives what the two alone give; data and attributes with a
  persistent reference give the attributes, `v_Data` and `v_PersistentRef`. In a search, `persistref` comes with both
  references only when neither data nor attributes are asked for.
- Accounts of other types, `malformed_value_types`: the number 7 is not found by the string "7" and is found by its
  four bytes; a boolean gives -50; 1.5 gives -26275 in an add and a search; a number beyond `Int32` is stored and
  given back as it is.
- Limits, `malformed_limit_or_return_value`: 1.5 and NaN give -26275, `true` -50. An add with a limit (1, one, all, 0)
  gives 0 and stores nothing, which D4 does not say: also over a stored item of the same key, and with each return key
  alone, `result` being left as it was. `malformed_value_types`: 7 and 4294967303 are one key, the second add giving
  -25299.
- `update_second_dictionary`: for a missing item an empty second dictionary gives -25300 and one with the class
  -25303; a return key `false` in the query is accepted; of two faults, the query's class, then its keys, come before
  the second dictionary.

## Not probed

Each choice below holds until the named inputs are recorded.

- Negative limits other than -1, -2 and -5: as -2. A negative one but -1 over a single match: an array of it.
  Neither is verified. `match_all_with_data` asks -1 and -2 over a single match (`only_*`) and `Int32.min`, `Int.min`
  and -4294967297 over two (`far_data_*`); the oracle has not answered those records yet.
- Persistence and separation of apps (D14) are held by a test on the target; a probe runs in one process.
- Locked devices and passcodes.
- The statuses of other numbers: an infinite or fractional limit or account gives -26275 as 1.5 does; a whole number
  that 64 bits do not hold counts as fractional. A boolean account in an update gives -50.
- A number account beyond `Int32` other than as recorded: it is known by the low 32 bits of its value, as
  `SecDbItem.c` reads it.
- An add with a match limit and several return keys: as with one.
- An empty second dictionary changes no date.
- Return keys with a number limit above 1, other than the sets of `match_all_with_data`: as with all.
- The classes `inet`, `apls`, `cert`, `keys` and `idnt`, the deprecated accessibility values, and every attribute or
  `m_`, `u_` or `v_` key that the area does not declare: they trap, naming the function and the key.
