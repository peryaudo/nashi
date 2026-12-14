<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/URLRequest

This is the spec memo for the area `Foundation/URLRequest` (PROMPT.md §7.6 step 2). It covers
the value type `URLRequest`, the classes `NSURLRequest` and `NSMutableURLRequest`, the three
enumerations nested in `NSURLRequest`, and the deprecated alias `MutableURLRequest`. Everything
below is a summary in our own words. The pages are cited by URL and not quoted. The pinned
oracle is iOS 26.2 (`oracle/ORACLE_ENV.json`).

## Sources

| Tag | Source |
|---|---|
| D-type | https://developer.apple.com/documentation/foundation/urlrequest |
| D-ns | https://developer.apple.com/documentation/foundation/nsurlrequest (including its sections "Reserved HTTP headers" and "Custom protocol properties") |
| D-mut | https://developer.apple.com/documentation/foundation/nsmutableurlrequest |
| D-member | The member pages under the three type pages, `https://developer.apple.com/documentation/foundation/<type>/<member>`. The exact URLs are the `url` fields of the area's entries in `api-docs/Foundation.json`, fetched 2026-12-13. |
| D-enum | https://developer.apple.com/documentation/foundation/nsurlrequest/cachepolicy-swift.enum , `…/nsurlrequest/networkservicetype-swift.enum` , `…/nsurlrequest/attribution-swift.enum` and their case pages |
| D-alias | https://developer.apple.com/documentation/foundation/mutableurlrequest |
| D-swift | The requirement pages of the Swift protocols the structure conforms to, under https://developer.apple.com/documentation/swift/ (`customstringconvertible/description`, `customdebugstringconvertible/debugdescription`, `customreflectable/custommirror`, `hashable/hash(into:)`, `equatable/==(_:_:)`), and https://developer.apple.com/documentation/foundation/referenceconvertible |
| D-objc | https://developer.apple.com/documentation/objectivec/nsobjectprotocol/isequal(_:) , `…/nsobjectprotocol/hash` , https://developer.apple.com/documentation/foundation/nscopying/copy(with:) , https://developer.apple.com/documentation/foundation/nsmutablecopying/mutablecopy(with:) , https://developer.apple.com/documentation/foundation/nscoding/encode(with:) |
| OSS-overlay | Apple's Swift Foundation overlay at swift-5.4-RELEASE, https://github.com/swiftlang/swift/blob/swift-5.4-RELEASE/stdlib/public/Darwin/Foundation/URLRequest.swift . This is an old release of Apple's own structure. Every fact taken from it is marked OSS-overlay and stays open until a golden confirms it on iOS 26.2. |
| OSS-corelibs | https://github.com/swiftlang/swift-corelibs-foundation/blob/main/Sources/FoundationNetworking/NSURLRequest.swift , Apple's Linux implementation. It was read only to see which questions exist. No behavior below is taken from it, because it does not claim to match Darwin. |

### Oracle coverage

The iOS 26.2 observations below cite public goldens in
`conformance/goldens/Foundation/URLRequest/` by probe name.

## Scope

- In scope:
  - `URLRequest`: the initializer, its 19 properties, the three header methods,
    `==`, `hash(into:)`, `description`, `debugDescription`, `customMirror`, the three type
    aliases and `ReferenceType`, and bridging to `NSURLRequest`.
  - `NSURLRequest`: `init(url:)`, `init(url:cachePolicy:timeoutInterval:)`, `init(coder:)`, the
    read-only properties, `value(forHTTPHeaderField:)`, `supportsSecureCoding`,
    `encode(with:)`, `isEqual(_:)`, `hash`, `copy(with:)` and `mutableCopy(with:)`.
  - `NSMutableURLRequest`: the settable properties, `setValue(_:forHTTPHeaderField:)` and
    `addValue(_:forHTTPHeaderField:)`.
  - `NSURLRequest.CachePolicy`, `.NetworkServiceType` and `.Attribution`, with their cases,
    `init(rawValue:)` and `rawValue`, plus `CachePolicy.reloadIgnoringCacheData`.
- All three request types expose `httpBodyStream` as `InputStream?`. This area
  uses the stream implementation in `Foundation/PropertyList` for `InputStream.init(data:)`
  (https://developer.apple.com/documentation/foundation/inputstream/init(data:)).
  The declaration and initializer compile on the oracle in `compile_class_InputStream`
  and `compile_InputStream_init_data`. General stream operations are outside this area.
- `api-docs` holds one entry for each identity. The entries of `InputStream` and
  `InputStream.init(data:)` are main's and stay in `Foundation/PropertyList` with that area's
  compile probes; this area's two `InputStream` compile probes are not named by an entry.
- The type entries of `URLRequest`, `NSURLRequest` and `NSMutableURLRequest` came from
  `Foundation/TypeIndex`. ADR-0137 left them unchanged for the rebase, to be moved by an item
  whose base holds them. They are now in this area, with the members transcribed and
  `compile_type_URLRequest`, `compile_type_NSURLRequest` and `compile_type_NSMutableURLRequest`
  as their compile probes. The three `httpBodyStream` entries name compile probes for
  their optional stream type and writable or read-only access.
- `NSMutableURLRequest.bind(to:)` takes an `NEHotspotHelperCommand`, a NetworkExtension type. It
  is out of this area and is not recorded in `api-docs`.
- The `init(URL:)` and `init(URL:cachePolicy:timeoutInterval:)` pages under `NSURLRequest` list
  no Swift availability in this memo. They are the pre-Swift-3 spellings that Swift imports as
  renamed stubs. `api-docs` records them with null availability, as it does for the other `URL:`
  spellings, and the target does not declare them. The documentation has two pages for
  `init(URL:)` with the same Swift declaration (`-9mck0`, and `-9plp8`, a synthesized copy);
  `api-docs` records the first only, since both are one Swift initializer. In the same way,
  `init(URL:cachePolicy:timeoutInterval:)` has a designated page (`-59r40`) and a convenience
  copy (`-7xiv0`); `api-docs` records the designated page only.
  `NSURLRequest(URL: u)` does not build on the simulator. The iOS 26.2 compiler reports the error
  "'init(URL:)' has been renamed to 'init(url:)'" and the note that `init(URL:)` was obsoleted in
  Swift 3 (compile diagnostic of an earlier source of `compile_NSURLRequest_legacy_URL_label`,
  oracle run 001797182860662-62662479). That probe now builds the request with the replacement
  label and records its URL.
- Sending a request (`URLSession`, `URLProtocol`) is outside this area. `Foundation/URLProtocol`
  depends on this one.
- Probes of this area use `URL(string:)` and `Data` only to build inputs and to compare outputs.

## Declarations (the target)

The Objective-C class heads provide the designated initializer and the two nullability
variants of `httpMethod`. A Swift subclass can call the designated initializer
and implement the required `init(coder:)` (`subclass_super_init_designated`).
The three types share a Swift state representation.

## Behavior the documentation states

Creating (D-type, D-member `urlrequest/init(url:cachepolicy:timeoutinterval:)`,
`nsurlrequest/init(url:)-7dmpd`, `nsurlrequest/init(url:cachepolicy:timeoutinterval:)-2giyj`)

- I1. `URLRequest(url:)` defaults the cache policy to `.useProtocolCachePolicy` and the timeout
  to 60.0 seconds. Both can be passed explicitly.
- I2. Both `NSURLRequest` initializers take a Swift `URL`. `NSURLRequest(url:)` uses the same
  two defaults. A subclass can call the three-argument initializer from its designated initializer
  (`subclass_super_init_designated`).

Method (D-member `…/httpmethod` of all three types)

- M1. When nothing was set, the HTTP method is `"GET"`.

Headers (D-member `…/value(forhttpheaderfield:)`, `…/setvalue(_:forhttpheaderfield:)`,
`…/addvalue(_:forhttpheaderfield:)`, `…/allhttpheaderfields`)

- H1. Field names are matched without regard to case when a value is read, set or appended.
- H2. `setValue` replaces any existing value of the field.
- H3. `addValue` appends to an existing value of the field, separated by a comma. If the field
  is absent, it adds the field.
- H4. `value(forHTTPHeaderField:)` returns `nil` when the field is absent.
- H5. `allHTTPHeaderFields` is a dictionary of every field and is settable on the mutable types.
- H6. D-ns names seven reserved fields that the loading system manages: `Content-Length`,
  `Authorization`, `Connection`, `Host`, `Proxy-Authenticate`, `Proxy-Authorization` and
  `WWW-Authenticate`. The page warns against setting them. It concerns sending, and says nothing
  about whether the request object stores them (H12).

Body (D-member `…/httpbody`, `…/httpbodystream`)

- B1. `httpBody` is the message body as `Data`.
- B2. A body and a body stream exclude each other. Setting one clears the other
  (D-member `nsmutableurlrequest/httpbody`, `…/httpbodystream`).
- B3. Copying keeps a body stream. Archiving with `NSCoding` loses it. See U34 for the
  oracle observations.

Cache, timeout and the other properties

- P1. `timeoutInterval` defaults to 60 seconds (D-member `urlrequest/timeoutinterval`).
- P2. `httpShouldHandleCookies` defaults to `true` (D-member `…/httpshouldhandlecookies`).
- P3. `allowsCellularAccess` defaults to `true` (D-member `nsmutableurlrequest/allowscellularaccess`).
- P4. `httpShouldUsePipelining` defaults to `false` (D-member
  `nsmutableurlrequest/httpshouldusepipelining`). It is deprecated from iOS 18.4.
- P5. `attribution` is `.developer` when not set (D-member `…/attribution`, D-enum).
- P6. `NetworkServiceType` names `.default` as the type for ordinary connections (D-enum). The
  page does not say it is the default value of the property (U5).
- P7. `assumesHTTP3Capable`, `requiresDNSSECValidation` and `allowsPersistentDNS` default to
  `false` (their D-member pages, in each of the three types).
- P8. `CachePolicy` names `.useProtocolCachePolicy` as the default (D-enum).
  `reloadIgnoringCacheData` is a static property replaced by `.reloadIgnoringLocalCacheData`.
  Whether the two values are equal is Q1b.
- P9. `NetworkServiceType.voip` is deprecated from iOS 13.0 in favor of `.voice` (D-enum case page).
- P10. `MutableURLRequest` is a deprecated alias of `NSMutableURLRequest` (D-alias).

Coding, copying and types

- C1. `NSURLRequest.supportsSecureCoding` is `true` (D-member `nsurlrequest/supportssecurecoding`).
- C2. Per D-type relationships, `URLRequest` conforms to `CustomDebugStringConvertible`,
  `CustomReflectable`, `CustomStringConvertible`, `Equatable`, `Hashable`,
  `ReferenceConvertible` and `Sendable`. Neither `Encodable` nor `Decodable` is listed.
- C3. `NSURLRequest` conforms to `NSCoding`, `NSSecureCoding`, `NSCopying`, `NSMutableCopying`,
  `CVarArg`, `Equatable` and `Hashable`. `NSMutableURLRequest` additionally lists `Sendable`.
- C4. A structure bridges to `NSURLRequest` and to its mutable subclass (D-ns, D-mut asides).

## Historical behavior from the old overlay (OSS-overlay)

The iOS 26.2 observations below describe the public results verified on the simulator.
The overlay's storage and forwarding details are historical implementation details.

- O1. The structure keeps a mutable reference and copies it on the first change when shared, so
  copies of a `URLRequest` are independent values.
- O2. Setting `httpMethod` to `nil` on the structure stores `"GET"`.
- O3. `description` is the URL's description, or the text `url: nil` when there is no URL.
  `debugDescription` equals `description`.
- O4. `customMirror` has the display style `struct` and these children, in order: `url`,
  `cachePolicy` (its raw value), `timeoutInterval`, `mainDocumentURL`, `networkServiceType`,
  `allowsCellularAccess`, `httpMethod`, `allHTTPHeaderFields`, `httpBody`, `httpBodyStream`,
  `httpShouldHandleCookies` and `httpShouldUsePipelining`.
- O5. `==` compares the two underlying objects with `isEqual(_:)`. `hash(into:)` combines the
  underlying object, so it uses that object's `hash`.
- O6. Bridging to Objective-C gives a copy of the reference. Bridging back gives a structure that
  holds a mutable copy of the object. A conditional bridge from `NSURLRequest` always succeeds.
- O7. An `NSURLRequest` placed in an `AnyHashable` is represented as a `URLRequest`.

## Oracle observations

- U1–U5. The `default_*_struct`, `default_*_ns`, and `default_*_mut` probes show GET,
  nil headers, nil body, nil main document URL and cookie partition, and default service type
  raw 0. Cellular, expensive and constrained access and cookie handling default to true.
  Ultra-constrained access, both DNS flags, HTTP/3 assumption and pipelining default to false.
  `body_empty_data_struct` preserves empty data, and `header_set_nil_removes_struct` leaves
  an empty dictionary after removal.
- U6–U13. The two-write set and add probes store the latest key spelling. Lookup matches the tested Unicode
  case variants. Append inserts a comma without a space, including for empty values.
  See `header_set_twice_key_spelling_struct`, `header_add_twice_key_spelling_struct`,
  `header_non_ascii_name_case_struct`, and `header_add_after_set_empty_struct`.
  The `header_*_struct` probes for empty names, spaces, colons, reserved fields, CRLF
  and LF show that all these names are stored, surrounding spaces are preserved,
  and values containing CRLF or LF are rejected by `setValue` on a field with no value.
  The other CR and LF paths have their own `*_struct` and `*_mut` probes: a bare CR
  (`header_value_with_cr_*`), a `setValue` on a field that already has a value
  (`header_set_crlf_existing_*`), `addValue` (`header_add_crlf_absent_*`,
  `header_add_crlf_existing_*`, `header_add_cr_existing_*`, `header_add_lf_existing_*`)
  and dictionary assignment (`header_assign_crlf_absent_*`,
  `header_assign_crlf_existing_*`, `header_assign_bare_cr_lf_*`). The golden of each
  is the statement of what that path does. On a fresh request, setting a value with a bare CR
  or appending a value with CRLF leaves an empty header dictionary
  (`header_value_with_cr_*` and `header_add_crlf_absent_*`). Setting nil for an absent field
  creates an empty dictionary (`header_set_nil_on_absent_struct`). Contrary to a
  replacement reading of H5, assignment merges dictionaries, and assigning nil leaves
  the fields in place (`header_assign_replaces_struct`, `header_assign_nil_struct`).
  Assigning two spellings of the same field produces one entry whose value is one of the
  inputs (`header_assign_case_conflict_count_mut`, `header_assign_case_conflict_count_struct`).
  In `header_assign_case_conflict_winner_mut` and `header_assign_case_conflict_winner_struct`,
  the last iterated entry supplies both the stored spelling and the value for the sampled
  two-entry collisions. Both iteration orders occurred for each tested pair.
- U14–U16. The `httpMethod_set_*_struct` probes show uppercasing of lowercase POST and
  the tested accented letter, with empty strings and trailing spaces preserved.
  `httpMethod_struct_nil` resets to GET. The `url_relative_kept_*` probes show that
  initializers resolve against the base, whereas assignment retains the relative string
  and base on both the structure and the mutable reference (`url_relative_kept_struct`,
  `url_relative_assign_mut`).
  `url_assign_nil_struct` clears the URL. The `timeout_set_*_struct` probes preserve
  negative, zero, fractional, tiny, large, infinite and NaN timeouts.
- Q1–Q4. The `*_raw_*` probes record policies protocol 0, ignore local 1, cache else
  load 2, cache only 3, ignore local and remote 4, and revalidate 5. Service types
  are default 0, VoIP 1, video 2, background 3, voice 4, responsive data 6,
  AV streaming 8, responsive AV 9 and call signaling 11. Attribution is developer 0
  or user 1. The `*_initRaw_*` and `roundtrip_*` probes preserve the sampled raw
  values, including UInt.max where sampled by the initializer.
  `CachePolicy_reloadIgnoringCacheData_alias` records the alias as 1.
- U17–U20. The `eq_differs_only_*` probes show that comparison uses URL, policy,
  main document URL, method, headers, attribution, cookie handling, access flags,
  HTTP/3 assumption, DNS flags and body stream identity (U35). It ignores body data,
  timeout, service type, cookie partition and pipelining. Only URL and policy affect the hash in those probes.
  Header order and name case are ignored and header value case matters
  (`eq_header_order`, `eq_header_name_case`, `eq_header_value_case`).
  Nil and empty headers are equivalent (`eq_empty_headers_vs_none`). Mutable
  and immutable references compare equal (`eq_ns_vs_mut_both_directions`).
- U21–U24. Bridging creates independent values and the structure bridges to a mutable
  reference (`bridge_struct_to_ns_class`, `bridge_struct_change_after_bridge`,
  `bridge_ns_mut_change_after_bridge`). Copies of immutable references keep identity
  and copies of mutable references are independent and mutable
  (`copy_ns_identity`, `copy_mut_class`). Mutable copies are independent
  (`mutableCopy_independent`). AnyHashable represents the reference as the structure
  (`bridge_anyhashable_base`).
- U25–U27. The structure uses its URL description or `url: nil`
  (`description_struct`, `description_struct_nil_url`). Reference descriptions
  contain the class, address and URL (`description_ns_masked`,
  `description_ns_debug_masked`, `description_ns_mut_masked`). The iOS 26.2 mirror has
  struct style and eleven children in O4 order through cookie handling. The older
  overlay also included pipelining as a twelfth child. The target follows the iOS 26.2
  child list (`mirror_display_style`, `mirror_labels`, `mirror_child_values_default`).
- U28–U30. The `coding_round_trip_*` probes preserve tested properties except
  pipelining, which reads back false after archiving true
  (`coding_round_trip_httpShouldUsePipelining`). U33 separately records how an
  explicit assignment changes the archive fields. The relative URL reads back
  absolute and empty data remains present.
  The `coding_decoded_class_of_*` probes preserve mutability. The wrong-root string
  returns nil without throwing (`coding_root_is_string`).
- U32. The archive probes for both mutable and immutable requests distinguish the two
  decoding entry points. For an archive written with secure coding enabled,
  `unarchiveTopLevelObjectWithData` returns nil and `unarchivedObject(ofClass:from:)`
  returns a request with method `PUT` (`coding_archive_immutable_secure`,
  `coding_archive_mutable_secure`). For an archive written with secure coding
  disabled, the first call returns a request with method `PUT` and the second
  throws (`coding_archive_immutable_nonsecure`, `coding_archive_mutable_nonsecure`).
  The latter result accounts for the nil method and equality recorded through
  `try?` in `coding_nonsecure_round_trip`. With a secure archive, a direct unarchiver
  configured for nonsecure decoding returns nil with no recorded error, both with and
  without an allowed class. A direct secure read without an allowed class returns nil
  and records NSCocoaErrorDomain code 4864. The secure read with an allowed request
  class returns method `PUT` (`coding_decode_direct_unarchiver`).
  `coding_decode_error_toplevel_secure` confirms that the convenience nonsecure read
  returns nil without throwing. The secure convenience read of a nonsecure archive
  throws NSCocoaErrorDomain code 4865 in both nonsecure archive probes.
- U33. The refreshed `coding_archive_fields_*` probes resolve the request object
  in both XML archive modes. The first three numbered fields describe the archive
  prefix and positional property count. Nonsecure archives continue with numbered
  fields, while secure archives use `__nsurlrequest_proto_prop_obj_0` onward.
  Every sampled secure archive also has a null `__nsurlrequest_proto_props`
  field, including those with an HTTP section.
  Using zero-based indices after the prefix, URL, timeout, cache policy, main
  document URL, cookie handling, cellular access and network service type occupy
  positions 1, 2, 3, 4, 5, 9 and 14 respectively. See the matching
  `coding_archive_fields_*` probes, including `networkServiceType_background`
  and `networkServiceType_voip` suffixes. The sampled values at position 6
  have bits 1, 3 and 6 set when cookies are disabled, cellular access is
  disabled and pipelining is explicitly assigned, respectively. In both coding
  modes, explicitly assigning either pipelining value sets bit 6 and adds an HTTP
  section (`coding_archive_fields_pipelining`, `coding_archive_fields_pipelining_off`).
  After secure decoding, the property reads false for either original assignment.
  Re-archiving in either coding mode retains bit 6 and the HTTP section
  (`coding_rearchive_decoded_pipelining_false`, `coding_rearchive_decoded_pipelining_true`).
  Bits 7 and 8 distinguish
  an explicitly assigned cache policy or timeout even when the assigned value
  is the default (`coding_archive_fields_cachePolicy_explicit_default` and
  `coding_archive_fields_timeout_explicit_default`).
  Passing the default policy and timeout explicitly to the mutable request initializer
  yields the same secure archive field summary as omitting them
  (`coding_archive_init_explicit_defaults`).
  Assigning a method, adding headers, or setting a body also makes an HTTP section
  appear. Assigning nil on a fresh structure creates the section and stores GET in
  both coding modes (`coding_archive_fields_method_nil_fresh`). After assigning PUT,
  assigning GET or nil keeps the section and stores GET
  (`coding_archive_fields_method_reset_get`, `coding_archive_fields_method_nil_after_put`). See
  `coding_archive_fields_method_explicit_get`, `coding_archive_fields_headers_empty_assign`,
  `coding_archive_fields_body_empty`.
  The section stores the method, a mutable header dictionary and the optional
  body. The dictionary's `__hhaa__` key holds CRLF twice followed by a base64
  binary property list. In the sampled payloads each header maps to a
  single-element array containing its stored value, including an empty string
  or an already comma-joined value. A header named `__hhaa__` appears in the
  payload under that name (`coding_archive_fields_headers_hhaa_name`).
  The target reads that header back from the payload.
  The named access fields for expensive and constrained networks change
  from 0 to 2 when disabled (`coding_archive_fields_expensive_off`,
  `coding_archive_fields_constrained_off`). The sampled HTTP/3 and persistent
  DNS fields change from 0 to 1 when enabled (`coding_archive_fields_http3`,
  `coding_archive_fields_persistentDNS`). The same values are recorded for
  ultra-constrained access and DNSSEC validation (`coding_archive_fields_ultraConstrained_on`,
  `coding_archive_fields_dnssec_on`). User attribution and the cookie
  partition are stored in named fields (`coding_archive_fields_attribution_user`,
  `coding_archive_fields_cookiePartition`).
  `coding_archive_keys_nonsecure` records one top key, 19 table entries,
  and class records for NSMutableURLRequest, NSMutableDictionary and NSURL.
- U31. Immutable subclass copies preserve identity. Copies of mutable subclasses
  and mutable copies of either subclass produce base mutable references
  (`subclass_ns_copy_class`, `subclass_mut_copy_class`).
- U34. A fresh structure has no body stream, and assigning nil clears an assigned
  stream (`body_stream_nil_struct`). Assigning a stream leaves the data body nil,
  including when data was already present (`body_stream_set_struct`,
  `body_stream_after_body_struct`). Assigning data clears the stream and keeps the
  assigned bytes (`body_after_stream_struct`). Copying a mutable reference preserves
  stream presence and a nil data body. Bridging that mutable request to the structure
  also preserves stream presence (`body_stream_copy_ns`).
  Archiving a mutable request with a stream succeeds in both modes. Secure decoding
  of the secure archive returns a request with a nil stream and a nil data body
  (`coding_stream_dropped_secure`). Secure decoding of the plain archive produces no
  request through `try?` (`coding_stream_dropped_plain`), consistent with U32.

- U35. Assigning nil to either body property clears the other on both mutable forms
  (`body_nil_assign_over_stream_struct`, `body_nil_assign_over_stream_mut`,
  `body_stream_nil_assign_over_body_struct`, `body_stream_nil_assign_over_body_mut`).
  Assignment, copying and bridging keep the original stream instance
  (`body_stream_identity_ns_copy`, `body_stream_identity_bridge`). Requests with
  otherwise equal properties compare equal when they share a stream, and unequal
  when only one has a stream or they have separate streams containing the same
  bytes. The hash stays equal in all three cases (`eq_body_streams_same_instance`,
  `eq_differs_only_httpBodyStream`, `eq_body_streams_two_instances`).
- U36. In both archive modes, a stream alone adds an HTTP section with method GET,
  a header dictionary containing the empty header payload, and a null body slot
  (`coding_archive_fields_body_stream`). The stream itself is lost (U34).
  Assigning nil on a fresh request and assigning nil after setting a stream
  produce the same HTTP section in both modes
  (`coding_archive_fields_body_stream_nil_fresh`,
  `coding_archive_fields_body_stream_nil_after_set`). The untouched request
  has no HTTP section (`coding_archive_fields_default`).
  Assigning nil to `httpBody` also produces that HTTP section and null body
  slot in both modes, whether the request is fresh or previously held data
  or a stream (`coding_archive_fields_body_nil_fresh`,
  `coding_archive_fields_body_nil_after_data`,
  `coding_archive_fields_body_nil_after_stream`).

## Archive wire compatibility

- U37. A probe run sees only the archives of its own system, so no probe hands the bytes of one
  system to the other. `coding_wire_graph_immutable_plain`, `…_immutable_secure`,
  `…_mutable_plain` and `…_mutable_secure` compare the two instead. Each writes an XML archive of
  a request with many properties set and records everything reachable from the root object, with
  references followed, the type of each value as written, the class chains and the decoded
  header payload. A target whose records equal the golden writes the archive content the
  simulator writes for the shapes sampled. The order of
  the object table and of the property list bytes inside the header payload is not compared.

  The four wire graphs record a `NSMutableURLRequest` class record with
  `NSURLRequest` and `NSObject` in its class chain, including for the object
  obtained through `copy()`. Positional fields 0, 5, 9 and 10
  are XML booleans. Positions 2, 12 and 13 are XML reals, and position 11
  is an integer. The named `assumesHTTP3Capable` and `allowsPersistentDNS`
  fields are booleans. The named access fields for expensive, constrained
  and ultra-constrained networks, `allowedProtocolTypes` and
  `requiresDNSSECValidation` are integers. Both `payloadTransmissionTimeout`
  and `startTimeoutTime` are reals. The probes set `Accept` and append through
  `accept`. The archive uses `Accept` both in the outer dictionary and in the
  decoded payload, where the comma-joined value is one array element. U6–U13
  describe the public dictionary's spelling after a two-write append sequence.
  U39 and U41 compare the public and archived spellings after further writes.

### Binary object table, header spellings and foreign archives

- U38. The binary request archive stores its version, format and property count as
  inline integers. The positional properties are references. Positions 0, 5 and 9
  share the true entry when all are true. Position 10 refers to a distinct false
  entry. Positions 12 and 13 share a real64 zero, distinct from the integer zero
  at position 11. The layout and sharing are recorded in
  `coding_archive_binary_table_nonsecure` and `coding_archive_binary_table_secure`.
  In `coding_archive_binary_table_equal_values`, the header value and cookie
  partition string share an entry. The equal method string has a separate entry.
  Equal URL strings share an entry, and
  the two URL objects have distinct entries. The cache policy and the HTTP
  section's integer have distinct entries despite the same value. The body data
  has its own entry even though its bytes spell the method.
- U39. In `coding_archive_header_case_set_twice`, the second set supplies the
  spelling for the public dictionary, the outer archive dictionary and the
  decoded header payload. In `coding_archive_header_case_add_repeated`, the
  third add supplies the spelling for all three views, which contain the
  comma-joined value. In `coding_archive_header_case_set_after_add`, set, add,
  then set with three casings preserves the first spelling in all three views
  and stores the final value. `coding_archive_header_case_set_then_add` sets
  `X-Key` and appends through `x-key`, then archives at once.
  `coding_archive_header_case_adds_set_then_add` appends twice and sets before
  the final differently cased append. The first records `x-key` with `a,b`
  in the public dictionary and in the outer dictionary of both binary archive
  modes. The second records `Accept` with `c,d` in those same views. In
  both cases the decoded payload uses the same spelling and wraps the joined
  value in a single-element array.
- U40. `coding_foreign_archive_nonsecure` and `coding_foreign_archive_secure`
  both record NSCocoaErrorDomain code 4864 for their reconstructed XML input.
  Both fixtures store the three positional prefix integers as object references.
  U38 records the corresponding prefix as inline integers in binary output.
  `coding_foreign_archive_inline_prefix_nonsecure` and
  `coding_foreign_archive_inline_prefix_secure` change only the three root values to
  inline integers, leaving their unused table entries in place. Both inputs decode as
  mutable requests and preserve the recorded URL, method, headers, body, timeout, policy,
  main document URL, cellular and expensive access settings, cookie handling, service
  type, attribution, partition identifier and HTTP/3 flag. Pipelining reads back false.
  For these fixtures, changing the prefix to inline integers resolves the rejection.

- U41. In `coding_archive_header_case_add_four`, the fourth append supplies the spelling
  for the public dictionary, the outer archive dictionary and the decoded header payload.
  In `coding_archive_header_case_same_then_add` and `coding_archive_header_case_same_then_set`,
  a set followed by an append with the same spelling allows the third write to supply
  the spelling in all three dictionaries. The third write joins the values for an
  append and leaves only the new value for a set.
- U42. In `coding_archive_header_case_add_five`, the fifth append supplies the spelling
  for the public dictionary, the outer archive dictionary and the decoded header payload
  in both coding modes. The public and outer dictionaries hold the five values joined
  by commas. The payload holds that same string as a single array element.
- U43. `coding_archive_header_case_add_sixteen` appends to one field with each of the
  sixteen casings of `X-Key` in turn. After each of the sixth to sixteenth appends it
  records the public dictionary, the outer archive dictionary and the decoded
  header payload in both coding modes. Each view uses the spelling from the
  latest append and holds the values in append order, joined by commas. The
  payload wraps the joined value in a single-element array.
- U44. `coding_archive_header_case_add_return` appends with `X-Key`, `x-key` and `X-Key`,
  and `coding_archive_header_case_add_return_middle` appends with `X-Key`, `x-key`,
  `X-KEY` and `x-key`. In both probes the latest append supplies the spelling for
  the public dictionary, the outer archive dictionary and the decoded header
  payload in both coding modes. The first sequence records `X-Key` with `a,b,c`.
  The second records `x-key` with `a,b,c,d`. The payload wraps each joined value
  in a single-element array.
- U45. `coding_archive_header_case_set_after_appends` sets `X-Key` to `a`,
  appends `b` as `x-key` and `c` as `X-KEY`, then sets `x-Key` to `d`.
  The final set supplies `x-Key` in the public dictionary, the outer archive
  dictionary and the decoded header payload in both coding modes. The public
  and outer dictionaries hold `d`, and the payload holds `[d]`. U39 records
  that a set after one differently cased append preserves the original spelling.

### UID descriptions and other coders

- U46. The parsed XML values for 0, 1, 7, 255 and 65536 and the parsed archive
  root reference for 1 do not cast to dictionaries. Describing and reflecting
  produce the same text in the form `<CFKeyedArchiverUID 0x# [0x#]>{value = n}`,
  with address digits masked by the probes
  (`coding_uid_description_parsed`, `coding_uid_description_archive_root`).
- U47. A custom keyed coder receives three positional Objective-C `i` integers
  and the named fields. A nonsecure coder receives the properties and trailing
  nil as positional objects. A secure coder receives them under the named
  property keys and terminal key from U33. The named fields use the Bool,
  CInt, Double, Int and object methods. The fresh immutable request encodes
  false at position 0 and zero flags. The sampled mutable requests encode true
  at position 0 and include bit 2 in their flags. The body stream adds the HTTP
  section with a nil data slot. See `coding_coder_keyed_encode_default`,
  `coding_coder_keyed_encode_configured`, `coding_coder_keyed_encode_secure`
  and `coding_coder_keyed_encode_body_stream`.
  Replaying the nonsecure calls reconstructs the recorded request properties
  on either class and resets pipelining to false
  (`coding_coder_keyed_decode_round_trip`,
  `coding_coder_keyed_decode_mutable_round_trip`). An empty coder returns nil
  after the first integer read without calling `failWithError`
  (`coding_coder_keyed_decode_no_keys`).
- U48. The unkeyed coder receives the three Objective-C `i` integers followed
  by the positional properties and a trailing nil. The configured request
  round trip consumes all 26 values. The recorded properties carried by named
  fields stay at their defaults. See `coding_coder_unkeyed_encode_default`,
  `coding_coder_unkeyed_encode_configured` and
  `coding_coder_unkeyed_decode_round_trip`.

- U49. In `coding_coder_keyed_decode_secure_replay` and
  `coding_coder_keyed_decode_secure_replay_default`, a custom keyed coder receives
  three Objective-C integer reads, then class-restricted reads with an empty
  allowed-class list for each positional object and for
  `__nsurlrequest_proto_props`. The named fields follow in the same order in both
  samples. The bound interface, tracker context and cookie partition reads
  allow NSString. The final read, for the content-disposition fallback array,
  allows NSArray and NSNumber. Both probes reconstruct a request equal to the
  original and record no decoder failure. The configured replay into the
  immutable class preserves the recorded properties and resets pipelining to
  false. The probes observe the documented Objective-C selectors
  `decodeObjectOfClass:forKey:` and `decodeObjectOfClasses:forKey:` on Darwin
  (D-member `nscoder/decodeobject(of:forkey:)`).
- U50. A freshly initialized mutable request writes true at position 0 and
  flags 4 (`coding_coder_keyed_encode_fresh_mutable`). An immutable request
  initialized with non-default cache policy and timeout writes false at
  position 0 and flags 384, with bits 7 and 8 set
  (`coding_coder_keyed_encode_initialized_immutable`). An immutable request
  decoded from the configured mutable request's custom coder writes true at
  position 0 and flags 398, retaining bit 2 from the encoded state
  (`coding_coder_keyed_encode_configured_immutable`).

- U51. Five public probes encode a request into a secure keyed coder, change
  one of the archive marker at position 0 and flag bit 2 in the stored fields,
  decode the result and encode it again, recording both fields at each step:
  `coding_coder_keyed_replay_marker_cleared`,
  `coding_coder_keyed_replay_marker_cleared_mutable`,
  `coding_coder_keyed_replay_flag_cleared`,
  `coding_coder_keyed_replay_marker_set` and
  `coding_coder_keyed_replay_flag_set`. The re-encoded marker keeps the decoded
  value, including a cleared marker when decoding into the mutable class. When
  the marker is true, re-encoding sets bit 2 even if the decoder supplied a
  cleared bit. When the marker is false, re-encoding keeps a set bit 2. The
  fresh immutable case in U47 records both fields clear.

- U52. Calling `mutableCopy()` on a decoded immutable request or bridging it
  through `URLRequest` and back preserves the stored marker and sets bit 2
  on re-encoding. Both results occur for each of the three stored pairs
  (marker false with bit 2 set or clear, marker true with bit 2 clear) in
  `coding_coder_keyed_state_mutable_copy` and `coding_coder_keyed_state_bridge`.
  A fresh immutable request also retains a false marker and gains bit 2
  after either operation (`coding_coder_keyed_state_fresh_mutable_copy` and
  `coding_coder_keyed_state_fresh_bridge`).
- U53. Setting the timeout on a decoded mutable request or on the bridged
  struct preserves the marker and re-encodes flags 260 (bits 2 and 8) for
  each of the three stored pairs from U52
  (`coding_coder_keyed_state_setter_mutable` and
  `coding_coder_keyed_state_setter_struct`).

- U54. `coding_coder_keyed_state_each_setter_mutable` and
  `coding_coder_keyed_state_each_setter_struct` decode a mutable request with
  the marker and bit 2 both cleared. The second probe bridges through
  `URLRequest` before re-encoding. Both preserve the cleared marker and
  set bit 2 even in the control case without any assignment. Each tested
  mutation also re-encodes with bit 2 set. Cache policy, cellular access,
  cookie handling and pipelining additionally set bits 7, 3, 1 and 6,
  respectively, for the values assigned by the probes.

- U55. U37 and U39 differ in archive format, header name and request setup. The
  `coding_archive_header_case_matched_*` probes set a header and append through a
  different casing, then encode the same request as XML and as binary, each with
  secure coding off and on. The `accept` probes use the names of U37 and the
  `custom` probes the names of U39. For each name, one probe has that header
  alone, one adds a second field (`_second_header`) and one adds a body
  (`_body`). In all six probes, the public dictionary, outer archive and
  payload use the same spelling across both formats and secure-coding modes.
  The field is spelled `Accept` in the accept probes and `x-key` in the custom
  probes. The second field keeps its `X-Test` spelling.
- U56. `coding_archive_header_case_adds_then_set_accept` and
  `coding_archive_header_case_adds_then_set_custom` append twice and set with
  three casings, and record the same views immediately after the set, with no
  final append. The public dictionary, outer archive and payload all use
  `Accept` and `X-KEY`, respectively, across both formats and secure-coding
  modes. The public and outer dictionaries contain `c` and the payload
  contains `[c]` in both probes.

### Unspecified header spelling

- U57. U55 and U56 establish spellings for the sampled writes to Accept and a
  custom field. They leave open whether the first write canonicalizes a name
  and which other field names use the same rules as Accept.
  `coding_archive_header_spelling_matrix` starts fresh requests with lowercase
  or mixed-case names, and separately starts with a conventional spelling and
  appends through a mixed-case name. It records the exact names and values in
  the public dictionary, the secure XML archive's outer dictionary and the
  decoded header payload. The inputs include all seven fields named in H6,
  other standard fields and a custom control. The API accepts open-ended
  field names and the cited documentation gives no exhaustive canonicalization
  table. The oracle result will establish the behavior of the sampled inputs.

- `coding_archive_header_spelling_matrix` records an initial lowercase set,
  an initial mixed-case set and a mixed-case append after a set for 30 field
  names. Most of the sampled standard names (for example `accept`,
  `accept-encoding`, `content-type`, `user-agent`, `host`) are stored in a
  conventional spelling (`Accept`, `Accept-Encoding`, ...) in the public
  dictionary, the outer archive and the decoded payload, from a lowercase or a
  mixed-case first write. `www-authenticate` and its mixed-case form become
  `Www-Authenticate`. `accept-charset`, `te` and the custom `x-probe-field` keep
  the spelling of the first write (`te`, `Te`, `AcCePt-cHaRsEt`, ...).

### Header spelling over the field name registry

- U58. No rule generates the spelling a request gives a field name: the matrix
  above rewrites `accept-encoding` but keeps `accept-charset`, rewrites `host` but
  keeps `te`, and rewrites `www-authenticate` to a spelling that is not the
  registry's (`Www-Authenticate`, not `WWW-Authenticate`). The documentation
  gives no table (D-member `…/setvalue(_:forhttpheaderfield:)`,
  `…/allhttpheaderfields`). So the domain must be recorded whole over a public
  range (R68). The range is the dated list of every Field Name of the IANA HTTP
  Field Name Registry that the memo of `Foundation/URLResponse` holds,
  `docs/spec/Foundation/URLResponse-http-field-names.txt` (260 names in registry
  order after three `#` lines, including the reserved name `*`; source
  https://www.iana.org/assignments/http-fields/http-fields.xhtml). The goldens
  cite that list's registry date; a newer registry revision is a new range and
  needs an oracle re-run.
- For each name, record on a fresh request, once with the name in all lower case
  and once in all upper case (Swift `lowercased()` / `uppercased()` of the listed
  name), with one field per request:
  - `setValue("v", forHTTPHeaderField:)` on a fresh `URLRequest`: the single key of
    `allHTTPHeaderFields`;
  - the same on a fresh `NSMutableURLRequest`, to show whether the two forms agree;
  - `addValue("v", forHTTPHeaderField:)` on a fresh `URLRequest`, to show whether
    an append that creates the field spells it as a set does;
  - whether `value(forHTTPHeaderField:)` with the opposite case finds `"v"`.
  The four public probes `header_iana_field_names_000`,
  `header_iana_field_names_065`, `header_iana_field_names_130`, and
  `header_iana_field_names_195` record the spelling of all 260 names. For
  both cases, the three operations agree and every opposite-case lookup
  finds the value. Of the 260 names, 53 share one recorded spelling across
  both cases, 206 preserve both distinct input spellings, and the reserved
  name `*` has identical input and output in both cases.
- The public `header_iana_field_names_*` probes cover the registry in batches
  of 65 names. Each batch records the registry date and the stored keys and
  opposite-case lookup result for each first-write operation. The holdout
  covers the same operations and registry range with a different URL and
  header value.
- The spelling of later writes (U39 to U45, U55, U56) is a separate question that
  those probes already settle for their sampled names; whether a rewritten name
  keeps its rewritten spelling after a differently cased append is recorded in the
  matrix's `appendMixed` rows for its 30 names and is not extended to the range.
- The target must take the spelling of each registry name from these goldens as a
  table over the whole range and write no rule or branch for a single name
  (PROMPT.md §2.3.1). On a first write outside the range, the target preserves
  the supplied spelling, as the matrix records for the custom control
  `x-probe-field`.

### Not probed

- For registry names outside the all-lowercase and all-uppercase inputs of
  U58 and the spellings sampled by U57, the target uses the same lookup by
  lowercase name. Setting a name such as `aLt-SvC` on a fresh request and
  recording its stored key would test that choice. For names outside the
  registry and the custom controls, a fresh set of `Host ` with a trailing
  space would test whether the request preserves the input spelling.
- U58 covers first writes. A set of `alt-svc` followed by an append through
  `aLt-SvC`, with a read of the stored key, would test whether the later
  write uses the same spelling for that registry name as the first. The
  target uses the same table for subsequent writes.

- The UID probes mask both addresses. The target uses the UID object address
  and a shared type address for the two positions.

- No probe decodes bytes actually emitted by the other system, and none can
  under the current probe model. A probe runs on one system at a time. Simulator
  bytes reach a source file only through a golden, and a probe recording them
  would require byte-identical archives from the target, which is more than
  this area requires (U37 does not compare object-table or payload order).
  Target bytes embedded in a probe would come from the implementation under
  test and go stale when its writer changes. The substitutes are the written
  content (U37), the binary layout (U38) and decoding reconstructed fixtures
  (U40). They do not establish that either system accepts the other's exact
  bytes.
