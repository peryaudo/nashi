<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreText/FontRegistration

Spec memo for the font manager of Core Text: registering and unregistering font files, the names it then offers,
and its errors. Documentation statements are own-words summaries of the cited pages.

State of this memo (2026-12-23): written from the documentation and the goldens of CoreText/LineMeasure. No probe of
this area has run.

## Sources

Read 2026-12-23, at most one page per second, the reference pages as their DocC data. `CT` is
`https://developer.apple.com/documentation/coretext`.

| Tag | Page |
|---|---|
| [regs] | CT/ctfontmanagerregisterfonturls(_:_:_:_:) |
| [unregs] | CT/ctfontmanagerunregisterfonturls(_:_:_:) |
| [reg] | CT/ctfontmanagerregisterfontsforurl(_:_:_:) |
| [unreg] | CT/ctfontmanagerunregisterfontsforurl(_:_:_:) |
| [graphics] | CT/ctfontmanagerregistergraphicsfont(_:_:), CT/ctfontmanagerunregistergraphicsfont(_:_:) |
| [ps], [fam] | CT/ctfontmanagercopyavailablepostscriptnames(), CT/ctfontmanagercopyavailablefontfamilynames() |
| [scope] | CT/ctfontmanagerscope |
| [error] | CT/ctfontmanagererror, its case pages and init(rawvalue:) |
| [domain], [urlskey] | CT/kctfontmanagererrordomain, CT/kctfontmanagererrorfonturlskey |

## Scope

The entries of area `CoreText/FontRegistration` in `api-docs/CoreText.json`: the two calls that take an array of
URLs, the two lists of names, `CTFontManagerError` and the two error constants.
`CTFontManagerRegisterFontsForURL`, `CTFontManagerUnregisterFontsForURL` and `CTFontManagerScope` have their entries
in [LineMeasure](LineMeasure.md); their behavior beyond one file in the process scope belongs to this memo.
`CFArray` and `CFURL` are LineMeasure's (`CFArray` is `NSArray`, `CFURL` is `URL` here).

`CGFont` is not declared, so `CTFontManagerRegisterGraphicsFont` and `CTFontManagerUnregisterGraphicsFont`
[graphics] are [gaps](../../known-gaps/CoreText/FontRegistration.md).

## Documented behavior

- D1. `CTFontManagerRegisterFontURLs` takes an array of file URLs of fonts or collections (TTC, OTC), a scope, a
  flag `enabled` and an optional handler, and returns nothing. Registered fonts take part in font descriptor matching
  in the calling process. A registered file should not be moved or renamed. [regs]
- D2. `enabled` says whether the fonts are offered to descriptor matching and to `CTFontManagerRequestFonts`. [regs]
- D3. The handler is called when errors arise and on completion, possibly several times. It receives an array of
  errors, empty when there is none, and `done`, true when the operation has finished. Returning false stops the
  operation. An error names the failing files under `kCTFontManagerErrorFontURLsKey`. [regs] [unregs] [urlskey]
  The registration page speaks of an array of font descriptors under that key and also of URLs; the key's page and
  the unregistration page say URLs.
- D4. `CTFontManagerUnregisterFontURLs` takes the URLs, the scope, which should be the one of the registration, and
  the handler. Unregistered fonts leave descriptor matching. The page says that on iOS it is for fonts registered
  with `CTFontManagerRegisterFontsForURL` or `...ForURLs`. [unregs]
- D5. `CTFontManagerRegisterFontsForURL` and `CTFontManagerUnregisterFontsForURL` answer true on success and false
  otherwise, and fill the error pointer on failure. [reg] [unreg]
- D6. `CTFontManagerScope` sets who sees a registration and how long it lasts; on iOS a user session is the current
  booted session. [scope] On iOS a persistently registered font is not offered to other processes by itself; they ask
  with `CTFontManagerRequestFonts`. [regs]
- D7. `CTFontManagerCopyAvailablePostScriptNames` gives the unique PostScript names of the available fonts.
  `CTFontManagerCopyAvailableFontFamilyNames` gives the names of the visible families, sorted for display. Both are
  arrays of strings. [ps] [fam]
- D8. An error of the domain `kCTFontManagerErrorDomain` has a code that is a `CTFontManagerError`. [domain]

The cases of `CTFontManagerError` [error]:

| Case | Meaning |
|---|---|
| `fileNotFound` | no file at the URL |
| `insufficientPermissions` | the file may not be accessed |
| `unrecognizedFormat` | unknown or unsupported format |
| `invalidFontData` | font data that could harm the system |
| `alreadyRegistered` | already registered in that scope |
| `exceededResourceLimit` | a system limit |
| `assetNotFound` | no such asset |
| `notRegistered` | not registered in that scope |
| `inUse` | in use, cannot be unregistered |
| `systemRequired` | required by the system, cannot be unregistered |
| `registrationFailed` | unexpected failure of the font provider |
| `missingEntitlement` | the provider lacks an entitlement |
| `insufficientInfo` | a descriptor does not name a file |
| `cancelledByUser` | cancelled by the user |
| `duplicatedName` | a font of the same name exists |
| `invalidFilePath` | the file is not in the app's bundle or an on-demand resource |
| `unsupportedScope` | the scope is not supported |

No page read gives the raw values. No rule generates them, so the domain must be recorded whole: the `rawValue` of
all 17 cases.

## Oracle answers (from CoreText/LineMeasure)

Goldens in `conformance/goldens/CoreText/LineMeasure/`.

- O1. `registration_results`, process scope: a first registration of a Liberation Sans file returns true and fills
  no error; a file already registered, a missing file and a file that is no font give false with the error filled.
- O2. `registration_error_details`: those three errors have the domain
  `com.apple.CoreText.CTFontManagerErrorDomain` and the codes 105, 101 and 104, in that order.
- O3. `scope_values`: `none` 0, `process` 1, `persistent` 2, `user` 2; `init(rawValue:)` gives a value for 0 to 5 and
  `UInt32.max`.
- O4. `line_unregistered_file_kerning`: `LiberationSans` is not found by name before its file is registered.

## Rules for the probes

- Test fonts of `conformance/fonts/` only. Register only the Liberation Sans files: the oracle's app names the BIZ
  files in `UIAppFonts`, so they are registered already, and unregistering one would change other probes.
  How a probe finds the files is in [LineMeasure](LineMeasure.md), "How the public probes find the font".
- Every probe undoes each registration it made, in every scope it used, before it ends, whatever the answers. A
  persistent registration outlives the process: unregister at the start too.
- Of the two lists record only whether `LiberationSans`, `LiberationSans-Bold`, `Liberation Sans` and the BIZ names
  are in them, how often each occurs, and differences of counts. Never a list or a total.
- Of a URL record the last path component or its index in the input, never a path. Of an error record domain, code
  and the keys of `userInfo`, not its description.
- A handler may run after the call returns or on another thread: wait for `done` with a time limit, and record
  whether it had been called when the call returned.

## Unspecified: confirm with a probe

Values
- U1. The raw values of the 17 cases, and which cases have the codes 105, 101 and 104 of O2. `init(rawValue:)` for
  -1, 0, 100 and numbers next to the recorded values of the cases that are no case's value: nil or which value.
- U2. The text of `kCTFontManagerErrorDomain` and of `kCTFontManagerErrorFontURLsKey`; equality of the first with
  the domain of O2.

The handler
- U3. One good file, two good files, an empty array, each with a handler: the number of calls, and per call the
  number of errors and `done`; called before the return or after; on the main thread or not.
- U4. One good file and one missing: whether the good one is registered; errors in one call or several; whether the
  call with errors has `done` false and a final call follows.
- U5. Returning false against true at the first error, with a bad URL first and a good one after it, and two bad
  ones: number of calls, and whether the good file is registered.
- U6. A nil handler: whether registration and unregistration still happen.
- U7. What an error holds under the URLs key: URLs or descriptors (D3), how many, and whether the failures of one
  cause share one error. Other keys of `userInfo`.

Registration
- U8. Error code of `RegisterFontURLs` and of `UnregisterFontURLs` for: a missing file; a text file; an empty file; a
  directory; the same file registered before; one URL twice in one array; a file not registered. Also whether
  each equals the code of the single-URL call.
- U9. A copy of a registered test font at another path (same PostScript name): success, or which code; after it,
  what unregistering the original and the copy answers.
- U10. `enabled` false: whether the font is found by name and listed, what a second registration with true answers,
  and what unregistration answers.
- U11. A URL that is not a file URL (`https:`): result and code.
- U12. A nil error pointer for a failing call: returns false, or the process ends. A pointer holding a value before
  a successful call: left, or set to nil.

Unregistration
- U13. `UnregisterFontsForURL`, each with return value, error code and lookup by name afterwards: after a
  registration; a second time; a file never registered; a missing file; a text file; a file deleted after its
  registration; the same file through another path (a symbolic link).
- U14. After a failed second registration, whether one unregistration removes the font or registrations are counted.
- U15. A font made before the unregistration: its PostScript name and the width of a line made after it.
- U16. Mixing the calls: registered by `RegisterFontURLs` and unregistered by `UnregisterFontsForURL`, and the
  reverse (D4).
- U17. Registering again after unregistering: whether it succeeds and the name is found.

Scopes
- U18. For each of `none`, `process`, `persistent` and `init(rawValue:)` 3: register a test font of the app bundle
  with `RegisterFontsForURL` and `RegisterFontURLs`; success or code, whether the name is found. `user` is
  `persistent` (O3). A scope is accepted when registration succeeds. `session` has no iOS declaration.
- U19. Cross-scope: registered in `process`, unregistered in `persistent` and the reverse; one file registered in
  both scopes: the second answer, and whether it stays findable after one is undone.
- U20. A file outside the bundle (a copy in the temporary directory) in the persistent and process scopes: success,
  or which code.

The lists
- U21. Before registration, after it, and after unregistration: membership of the Liberation Sans names in both
  lists, the count differences, and the occurrences of the family name with both faces registered.
- U22. Whether the BIZ names of `UIAppFonts` are listed.
- U23. Whether the names of a persistent registration and of one with `enabled` false are listed.

## Not probed

- Unregistering a BIZ file of `UIAppFonts`: it would change the other probes of the run. A separate app with its own
  `UIAppFonts` font would settle it.
- Collections (TTC, OTC) (D1): there is no test collection.
